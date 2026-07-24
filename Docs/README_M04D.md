# M04D — Stress Intelligence RC1

M04D is a pure intelligence aggregator. It does not call MT5 account, position, symbol, or trade APIs.

## Inputs

- `NOAT_StressInput`: immutable account metrics supplied by the framework snapshot/account layer.
- `NOAT_ExposureHealth`: frozen output from M04C.
- `NOAT_StressPolicy`: weights and risk thresholds.

## Outputs

`NOAT_StressHealth` provides:

- drawdown, free-margin, floating-loss, exposure, and loss-velocity stress;
- component stages and scores;
- overall score;
- final stage;
- weakest component;
- recommendation: `ALLOW`, `WAIT`, `REDUCE_EXPOSURE`, `BLOCK_NEW_ORDER`, or `EMERGENCY_EXIT`;
- machine-readable reason.

## RC1 compile/runtime gate

Compile directly from the repository:

`MQL5/Experts/NOAT/CompileTest/Test_M04D_StressIntelligence_RC1.mq5`

The test deliberately uses a repository-relative include path.

Expected:

- `0 errors, 0 warnings`
- `[M04D-RC1][FINAL][PASS] pass=8 fail=0`
