# M04D Stress Intelligence RC1

## Added
- Pure `CNOAT_StressIntelligenceEngine` aggregator with no direct MT5 API access.
- Account stress input contract and stress policy.
- Equity drawdown, margin level, free margin, floating loss, M04C exposure, and loss-velocity components.
- Deterministic final stage and weakest-component selection.
- Framework recommendation: ALLOW / WAIT / REDUCE_EXPOSURE / BLOCK_NEW_ORDER / EMERGENCY_EXIT.
- Eight-case repository compile/runtime test using a relative include path.

## Test target
- 0 errors
- 0 warnings
- [M04D-RC1][FINAL][PASS] pass=8 fail=0
