# NOAT M05-002 Strategy Sandbox

## Added

- `MQL5/Include/NOAT/Strategy/Demo/NOAT_DemoStrategy.mqh`
- `MQL5/Experts/NOAT/Sandbox/NOAT_StrategySandbox.mq5`

## Updated

- `Test_M05_StrategyRuntime_RC1.mq5` now uses repository-relative include:
  `../../../Include/NOAT/Strategy/NOAT_StrategyRuntime.mqh`

## Runtime behavior

The sandbox registers and starts one demo strategy, builds an immutable per-tick context, evaluates the strategy, validates the returned execution intent, and renders the runtime state and trace with `Comment()`.

No MT5 trade API is called and no live order is sent.

The demo emits `WAIT` for nineteen evaluations and then emits one alternating BUY/SELL `OPEN` intent on the twentieth evaluation. Volume remains zero because sizing belongs to the future Risk layer.
