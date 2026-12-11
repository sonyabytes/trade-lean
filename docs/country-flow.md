# Mapping a country's trade agreements

The same five steps work for every country. Canada was the first one run through them.

## Steps

1. **Run the research workflow** from Claude Code in this repo:

   > ultracode: run the `map-country-agreements` workflow with args `{"country": "Mexico"}`

   Optional args:
   - `skipOriginFor`: ids whose rules of origin are already modelled in `TradeLean/Agreements/` or a country registry (saves research time).
   - `knownIds`: ids already mapped, for reference.
   - `scope`: free text that narrows or widens what counts for this run. It overrides the default lists. Use it for EU member states (map only what the state signed in its own name, since EU agreements live in the European Union map) and for countries with an unusual history (the UK before and after Brexit).
   - `criticRounds`: how many completeness-critic rounds to allow (default 3). Large countries were still finding agreements in round 3, so use 5 for them.

   A workflow can start at most 1000 agents, and each agreement in force costs 2 (extract and verify). Past that limit, the workflow extracts FTAs, investment, WTO, plurilateral and internal instruments first. It keeps the rest as status-only records with the gap `not extracted: workflow agent cap`, and logs their ids.

2. **Save the result** the workflow returns to `data/<country>/agreements.json`, with the country name lowercased and spaces turned into hyphens (`data/mexico/agreements.json`).

3. **Generate the Lean records:**

   ```sh
   python3 scripts/gen_lean.py Mexico
   ```

   This writes `TradeLean/Mexico/<Category>.lean` plus `TradeLean/Mexico/All.lean`. Never edit those files by hand. Fix the JSON and rerun the script.

4. **Write the facts** in `TradeLean/<Country>/Facts.lean`. These are theorems over the generated data, such as "every FIPA with investor–state dispute settlement has a cooling-off period of at least 6 months". Add `import TradeLean.<Country>.Facts` to `TradeLean.lean`.

5. **Build and ship:** run `lake build`, then open a PR. CI runs the same build.

## What the workflow does

Source: `.claude/workflows/map-country-agreements.js`.

| Phase | Agents | Output |
|---|---|---|
| Discover | 5 finders, one per source category: FTAs, investment treaties, WTO and plurilateral agreements, internal agreements, and other instruments (cooperation, sectoral, mutual recognition) | candidate list |
| Complete | A critic, run up to 3 rounds until it finds nothing new. It looks for missing agreements, duplicates and wrong statuses | complete list |
| Extract | 1 agent per agreement in force. It reads the official text and records every provision that has a number or a yes/no answer, with the article and a verbatim quote | provisions |
| Verify | 1 adversarial agent per agreement. It opens the text itself and tries to refute each provision | verdicts |

Verdicts are applied before the result is returned:

| Verdict | What happens |
|---|---|
| `refuted` | The provision is dropped and listed under `dropped`. |
| `corrected` | The provision takes the verifier's value or article. |
| `confirmed` | Kept as is. |
| `unverifiable` | Kept, but marked so you can treat it with care. |

Every provision keeps its `verification` tag in Lean, so a theorem can restrict itself to confirmed data.

Agreements that are signed but not in force, terminated, or superseded are kept as status-only records, so the map shows the whole history.

## Standard provision keys

Extractors use shared keys so provisions can be compared across agreements and across countries. Examples:

- `isds.cooling_off_months`
- `term.withdrawal_notice_months`
- `dispute.consultation_days`
- `procurement.threshold.goods_central`
- `ip.patent_term_years`

The full list is in `STANDARD_KEYS` inside the workflow. Agreements can add their own snake_case keys for anything else.

## Two layers in Lean

| Layer | Where | Depth |
|---|---|---|
| `Instrument` | `Core/Instrument.lean`, generated per country | Every agreement, with its numeric and yes/no provisions |
| `Agreement` | `Core/Agreement.lean`, `Canada.lean`, `UnitedStates.lean` | Rules of origin in depth, hand-written, with proofs about the formulas |
