# NOAT Framework M06-001 — Event Infrastructure

## Added

- `NOAT_EventTypes.mqh`
- `NOAT_Event.mqh`
- `NOAT_IEventListener.mqh`
- `NOAT_EventDispatcher.mqh`
- `Test_M06_EventDispatcher_RC1.mq5`
- `NOAT_EventSandbox.mq5`

## Compile test

Compile:

`MQL5/Experts/NOAT/CompileTest/Test_M06_EventDispatcher_RC1.mq5`

The test validates initialization, subscription, event sequencing, delivery counters, two event types, and unsubscribe behavior.

## Runtime sandbox

Attach:

`MQL5/Experts/NOAT/Sandbox/NOAT_EventSandbox.mq5`

The sandbox publishes one heartbeat every 50 ticks and never sends a live order.

## Include convention

```cpp
#include "../../../Include/NOAT/Infrastructure/Event/NOAT_EventDispatcher.mqh"
```
