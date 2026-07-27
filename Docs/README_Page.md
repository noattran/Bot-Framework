# M08-002-002 — NOAT Page RC1

## Purpose

`CNOAT_Page` is the independent page-state object used by the Dashboard Framework.
It owns only page metadata and a stable registry of section names.

It does not depend on:

- `CNOAT_Dashboard`
- Renderer
- Theme
- Layout
- Chart objects
- Strategy code

## Public behavior

- Initialize and shutdown a page.
- Activate and deactivate a page.
- Enable and disable an inactive page.
- Add, remove and query section names.
- Enable or disable a section placeholder.
- Track dirty state, revision and last change reason.
- Expose `Render()` and `Update()` as future integration hooks.

## RC1 limitation

Sections are registry entries only. The real `CNOAT_Section` object is delivered by the next commit.
No chart object is created in this module.

## Compile gate

Compile:

`MQL5/Experts/NOAT/CompileTest/Test_M08_002_002_Page_RC1.mq5`

## Runtime gate

Run:

`MQL5/Experts/NOAT/Sandbox/NOAT_PageSandbox.mq5`

Expected journal includes:

`M08-002-002 PAGE SANDBOX ONLINE pages=4 active=OVERVIEW`

and page switching among OVERVIEW / RISK / PNL-LOST / DEBUG every two seconds.
