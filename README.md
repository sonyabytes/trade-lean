# TradeLean

Rules of origin from Canada's and the United States' free trade agreements, formalized in Lean 4 (no Mathlib).

Build: `lake build`. If it compiles, every theorem below is checked.

## Layout

| Path | What's in it |
|---|---|
| `TradeLean/Core/` | Shared vocabulary: value-test formulas (`Origin`), parties (`Country`), the `Agreement` record |
| `TradeLean/Agreements/` | Detailed models of single agreements: `USMCA`, `CETA` |
| `TradeLean/Canada.lean` | All 16 Canadian FTAs in force |
| `TradeLean/UnitedStates.lean` | All 14 US FTAs in force |
| `TradeLean/Partners.lean` | Canada vs US: partners, de minimis, thresholds |
| `TradeLean/Compare.lean` | One good under USMCA vs CETA |
| `TradeLean/Canada/` | All 225 public Canadian trade instruments, generated from `data/canada/agreements.json`, plus `Facts.lean` |
| `TradeLean/Mexico/` | All 186 public Mexican trade instruments, generated from `data/mexico/agreements.json`, plus `Facts.lean` |
| `TradeLean/UnitedStates/` | All 533 public US trade instruments, generated from `data/united-states/agreements.json`, plus `Facts.lean` |
| `TradeLean/Germany/` | Germany's own 238 instruments (mostly BITs; EU-level deals are in the EU map), from `data/germany/agreements.json`, plus `Facts.lean` |
| `TradeLean/France/` | France's own 917 instruments (BITs, commerce and establishment treaties, bilateral trade and cooperation agreements; EU-level deals are in the EU map), from `data/france/agreements.json`, plus `Facts.lean` |
| `TradeLean/UnitedKingdom/` | The UK's 313 instruments (post-Brexit FTAs, BITs, WTO, Common Frameworks), from `data/united-kingdom/agreements.json`, plus `Facts.lean` |
| `TradeLean/EuropeanUnion/` | The EU's 408 instruments (FTAs, association agreements, WTO, sectoral deals, its own treaties), from `data/european-union/agreements.json`, plus `Facts.lean` |
| `TradeLean/CrossCountry.lean` | Checks that separate country runs read shared agreements (USMCA, CETA, the EU–UK agreement, TRIPS, DSU) the same way |
| `data/research/` | Research notes behind every record, with source URLs |

Each `Agreement` record stores the value tests the agreement allows, its de minimis allowance, and how it cumulates inputs from other members. Every field cites its article in the official text.

## What Lean checks

- **General formulas** (`Core/Origin.lean`): a build-down test at t% is the same as a MaxNOM cap at (100 − t)%. That is why US-style and EU-style rules can be compared at all.
- **Partners** (`Partners.lean`): the US has 20 FTA partners and Canada has 26 (the EU counts as one). They share 12 partners. The 13 partners only Canada has and the 7 only the US has are listed exactly.
- **Rules** (`Partners.lean`): every Canadian FTA has a 10% de minimis. Five older US FTAs have none. The only value thresholds that apply to every good are the US 35% tests. Everything else is set product by product.

## Scope

- Only the *general* origin rules are covered. The per-product thresholds in each agreement's product-specific-rules annex are not modelled yet.
- `confidence := .medium` marks records where part of the official text could not be retrieved (CUKTCA, CIFTA, Canada–Indonesia, US–Bahrain).
- The 2025–2026 US framework and "reciprocal trade" deals have no rules-of-origin chapter with value thresholds, so they are not included.

## Mapping a whole country

`docs/country-flow.md` describes the reusable flow. A research workflow finds every public trade agreement a country is in and pulls checked provisions from the official texts. `scripts/gen_lean.py` then turns the result into Lean.

## Adding an agreement by hand

1. Add any new parties to `TradeLean/Core/Country.lean` (both the constructor and `Country.all`).
2. Add an `Agreement` record to the country file, citing articles from the official text.
3. Add it to that file's `agreements` list and run `lake build`. Counts in `Partners.lean` will fail until you update them, which is intended.
