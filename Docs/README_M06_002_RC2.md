# NOAT Framework — M06-002 EventBus RC2

M06-002 upgrades Event Infrastructure from the RC1 dispatcher into a production-oriented synchronous EventBus for MT5.

## Added

- Event-type subscriptions.
- Listener priority from -1000 to 1000; higher priority runs first.
- Sticky events and replay for late subscribers.
- Circular history of the latest 100 published events.
- Dispatcher statistics: published, delivered, dropped, errors, sticky replay, average and maximum dispatch time.
- Deterministic fixed-capacity storage; no dynamic allocation in the dispatcher.
- Dispatch-depth guard for nested publish calls.
- Stress test with configurable event count, default 100,000.

## Compile tests

- `MQL5/Experts/NOAT/CompileTest/Test_M06_EventDispatcher_RC2.mq5`
- `MQL5/Experts/NOAT/CompileTest/Test_M06_EventDispatcher_Stress_RC2.mq5`

## Runtime sandbox

- `MQL5/Experts/NOAT/Sandbox/NOAT_EventSandbox_RC2.mq5`

The sandbox does not send live orders.

## Include convention

Compile tests and sandbox use repository-relative includes:

```cpp
#include "../../../Include/NOAT/Infrastructure/Event/NOAT_EventDispatcher.mqh"
```

## Compatibility

The RC1 `Subscribe(listener, event_type, error)` and `Publish(...)` call patterns remain compatible through default parameters.
