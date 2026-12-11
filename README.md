# TradeLean

Rules of origin from real trade agreements, formalized in Lean 4 (no Mathlib).

| File | What it covers |
|---|---|
| `TradeLean/USMCA.lean` | USMCA Ch. 4: RVC test (Art. 4.5), de minimis (Art. 4.12) |
| `TradeLean/CETA.lean` | CETA origin protocol: MaxNOM % (EXW) rules, 10% tolerance (Art. 6) |
| `TradeLean/Compare.lean` | Same Canadian good under both agreements |

Build: `lake build`

Next ideas:
1. Tariff-shift rules (needs an HS-code type).
2. USMCA auto rules (75% net cost, Art. 4.5 + Appendix).
3. Cumulation: USMCA Art. 4.11 vs CETA bilateral cumulation.
