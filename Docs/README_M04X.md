# M04X — Intelligence Manager RC2

## Purpose

M04X aggregates the frozen M04C Exposure Intelligence and M04D Stress Intelligence outputs into one immutable decision snapshot for Strategy, Risk, Executor, Dashboard, and DEBUG consumers.

M04X does not calculate exposure or stress. It consumes their public health structures only.

## Public inputs

- `NOAT_ExposureHealth`
- `NOAT_StressHealth`
- `NOAT_IntelligenceManagerPolicy`

## Public output

`NOAT_UnifiedIntelligence` contains:

- source health snapshots;
- unified decision;
- `allow_new_entry`;
- `allow_scaling`;
- `reduce_exposure`;
- `emergency_stop`;
- primary decision source;
- standardized reason text.

## Default policy

| Input condition | Unified decision |
|---|---|
| Stress `EMERGENCY_EXIT` | `EMERGENCY_STOP` |
| Stress `BLOCK_NEW_ORDER` | `BLOCK` |
| Exposure `CRITICAL` | `BLOCK` |
| Exposure `DANGER` | `BLOCK` |
| Stress `REDUCE_EXPOSURE` | `REDUCE` |
| Exposure `HIGH` | `REDUCE` |
| Exposure `MODERATE` or Stress `WAIT` | `WAIT` |
| Healthy Exposure and Stress | `ALLOW` |

The most restrictive decision wins. A tie is attributed to Stress because M04D is the higher-level account stress assessment and already consumes M04C exposure.

## Invalid input

By default, an invalid Exposure or Stress health object returns:

- `Evaluate() == false`;
- `valid == false`;
- `decision == BLOCK`;
- `reason == INPUT_INVALID`.

## Compile test

Compile:

`MQL5/Experts/NOAT/CompileTest/Test_M04X_IntelligenceManager_RC2.mq5`

Expected runtime summary:

`[M04X-RC2][FINAL][PASS] pass=9 fail=0`

## Scope note

The supplied baseline contains public M04C Exposure and M04D Stress modules. It does not contain a separate Account Intelligence public type/module. RC2 therefore aggregates exactly the public modules present in the verified baseline and does not invent an Account dependency.
