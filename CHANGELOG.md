# M04C Exposure Intelligence RC1

## Added
- Standalone immutable exposure snapshot model.
- Account-wide BUY/SELL, gross/net lot, floating PNL and position aggregation.
- Per-symbol and per-MagicNumber exposure aggregation.
- Directional imbalance and symbol concentration ratios.
- Configurable five-stage exposure policy: LOW / MODERATE / HIGH / DANGER / CRITICAL.
- Overall exposure score separated from final stage.
- Deterministic weakest-component classification.
- Seven synthetic compile/runtime test cases.

## Gate
- MetaEditor: 0 errors, 0 warnings.
- Runtime: `[M04C-RC1][FINAL][PASS] pass=7 fail=0`.
