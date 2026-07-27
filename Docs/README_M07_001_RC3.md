# M07-001 RC3 — Telemetry compile fix

## Fixed

`CNOAT_TelemetryManager::SubscribeToEvent()` now explicitly upcasts `this`
to the frozen M06 `INOAT_EventListener*` interface before calling
`CNOAT_EventDispatcher::Subscribe()`.

This fixes:

- `cannot convert parameter 'CNOAT_TelemetryManager&' to 'INOAT_EventListener*'`
- the secondary `expression not boolean` warning caused by the unresolved call

M06 EventDispatcher API is unchanged.
