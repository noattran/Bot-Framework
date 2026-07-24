# M04C Exposure Intelligence RC2

## Fixed
- Corrected contradictory TC04/TC05 fixtures: directional imbalance and symbol concentration are now isolated independently.
- Concentration thresholds changed to LOW <60, MODERATE <75, HIGH <80, DANGER <95, CRITICAL >=95.
- Weakest-component selection now uses worst stage, then explicit exposure business priority, then score only for equal priority.

## Test target
- 0 errors
- 0 warnings
- [M04C-RC2][FINAL][PASS] pass=7 fail=0

## M04C RC2 compile fix
- Split long `PrintFormat` calls in the RC2 compile test into MQL5-safe smaller calls.
- Kept Exposure Engine API and classification logic unchanged.
- RC2 test scenarios remain isolated for imbalance and concentration.
