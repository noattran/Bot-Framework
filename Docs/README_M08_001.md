# NOAT Framework — M08-001 Dashboard Core RC1

## Scope

M08-001 introduces the reusable chart-dashboard foundation:

- Dashboard lifecycle: initialize, render, hide/show, shutdown.
- Persistent multi-page manager. The selected page is not reset in `OnTick()`.
- Reusable chart objects. Rendering updates existing objects instead of deleting and recreating them every tick.
- Standard pages demonstrated by the sandbox: `OVERVIEW`, `RISK`, `PNL-LOST`, `DEBUG`.
- Mandatory `Max Float Lost` metric demonstrated in the sandbox.
- Page switching through `OBJ_BUTTON` and `OnChartEvent()`.

## MQL5 design constraints

- Fixed-size arrays are used for pages and rows; no C++ STL containers.
- No C++ pointer casts or direct `this` conversion.
- Classes are composed by value.
- Object reuse is based on deterministic names and `ObjectFind()`.
- Tests use repository-relative include paths.

## Compile gate

Compile:

1. `MQL5/Experts/NOAT/CompileTest/Test_M08_DashboardCore_RC1.mq5`
2. `MQL5/Experts/NOAT/Sandbox/NOAT_DashboardSandbox.mq5`

Then attach the sandbox to a chart and verify:

- Dashboard appears immediately.
- All four pages switch immediately when clicked.
- Text does not overlap after repeated switching.
- Selected page remains unchanged on subsequent ticks.
- Dashboard does not visibly flicker.
- `Max Float Lost` updates and remains the worst observed floating value.

## Not in M08-001

- Widget plug-in interfaces.
- Dashboard event/telemetry adapter.
- Per-symbol page factories.
- Dragging and persisted position.
- Tables, progress bars and charts.

These remain for later M08 commits after RC1 passes compile and runtime gates.
