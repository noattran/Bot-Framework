# M05 — Strategy Framework RC1

M05 introduces the common strategy contract and runtime used by all future NOAT launchers.

## Added

- `NOAT_StrategyTypes.mqh`
- `NOAT_IStrategy.mqh`
- `NOAT_StrategyRegistry.mqh`
- `NOAT_StrategyRuntime.mqh`
- `Test_M05_StrategyRuntime_RC1.mq5`

## Scope

- Stable strategy identity.
- Strategy lifecycle.
- Registry with duplicate-ID protection.
- Runtime initialization/start/suspend/shutdown.
- Immutable evaluation context passed by const reference.
- Validated strategy result and structured trace.
- Trade-event broadcast without direct MT5 trade execution.

## Compile test

Compile:

`MQL5/Experts/NOAT/CompileTest/Test_M05_StrategyRuntime_RC1.mq5`

MetaEditor compile result must be supplied before M05 is marked PASS or frozen.
