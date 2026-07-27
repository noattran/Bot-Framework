# NOAT M07-001 RC1 — Telemetry Infrastructure

## Added

- `NOAT_TelemetryTypes.mqh`
- `NOAT_TelemetryRecord.mqh`
- `NOAT_ITelemetrySink.mqh`
- `NOAT_TelemetryManager.mqh`
- `NOAT_ConsoleSink.mqh`
- `NOAT_MemorySink.mqh`
- Compile/runtime test EA
- Runtime sandbox EA

## Runtime path

`EventBus -> TelemetryManager -> ConsoleSink / MemorySink`

The manager also accepts direct telemetry records for framework diagnostics that are not domain events.

## Compile test

`MQL5/Experts/NOAT/CompileTest/Test_M07_Telemetry_RC1.mq5`

## Runtime sandbox

`MQL5/Experts/NOAT/Sandbox/NOAT_TelemetrySandbox.mq5`

## Include rule

Tests and sandboxes use repository-relative includes:

```cpp
#include "../../../Include/NOAT/Infrastructure/Telemetry/NOAT_TelemetryManager.mqh"
```

## Status

RC1. Compile and runtime validation must be performed in MetaEditor before Freeze.
