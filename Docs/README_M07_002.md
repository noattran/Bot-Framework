# M07-002 — Telemetry Sink Registry, FileSink and shared Logger

## Scope

- Adds `CNOAT_TelemetrySinkRegistry` as the single sink collection owned by `CNOAT_TelemetryManager`.
- Preserves the M07-001 `AddSink(pointer)` API and adds MQL5-safe reference overloads.
- Adds `CNOAT_FileSink` with daily files and configurable flush frequency.
- Adds `CNOAT_Logger`, a shared facade that routes framework logs through Telemetry instead of direct `Print()` calls.

## Output location

Terminal-local mode:

`MQL5/Files/NOAT/Logs/YYYYMMDD/Framework_YYYYMMDD.log`

Common-files mode:

`Terminal/Common/Files/NOAT/Logs/YYYYMMDD/Framework_YYYYMMDD.log`

## File format

One tab-separated record per line:

`timestamp level kind source category message symbol strategy correlation event_sequence record_sequence`

Tabs and line breaks inside text fields are escaped.

## MQL5 ownership rule

The registry does not delete sinks. The launcher/module creating a dynamically allocated sink must delete it only after `TelemetryManager.Shutdown()` or after unregistering it.

## Verification

Compile and run:

- `MQL5/Experts/NOAT/CompileTest/Test_M07_FileSink_RC1.mq5`
- `MQL5/Experts/NOAT/Sandbox/NOAT_TelemetryFileSandbox.mq5`
