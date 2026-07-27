# M08-002 Widget Framework RC1

## Scope

M08-002 introduces a reusable widget layer above MT5 chart objects.

RC1 contains five basic widget types:

- Label
- Value
- Status
- Section
- Separator

## MQL5 design decision

RC1 intentionally uses fixed-capacity widget models and composition instead of a C++-style polymorphic pointer hierarchy. This avoids pointer ownership ambiguity and keeps the implementation compatible with MQL5 object semantics.

## Public API

Use `CNOAT_WidgetPanel`:

```cpp
panel.AddSection("market", "MARKET", error);
panel.AddValue("spread", "Spread", "18 pts", error);
panel.AddStatus("decision", "Decision", "WAIT", error, clrYellow);
panel.AddSeparator("sep", error);
panel.AddLabel("note", "Sandbox only", error);
panel.Render(false);
```

Widget keys are stable identities. Reusing the same key updates the existing widget instead of appending another widget.

## Ownership

- `CNOAT_WidgetPanel` owns the container and renderer by composition.
- No dynamic `new` allocation is used.
- Renderer owns only chart objects identified by its prefix.
- `Shutdown()` deletes those chart objects.

## Render behavior

- A widget update marks the container dirty only when data actually changes.
- `Render(false)` skips work when the container is clean.
- Chart objects are reused by stable slot names.
- Unused slots are cleared rather than continuously recreated.

## Compile gate

Compile:

- `MQL5/Experts/NOAT/CompileTest/Test_M08_Widget_RC1.mq5`
- `MQL5/Experts/NOAT/Sandbox/NOAT_WidgetSandbox.mq5`

RC1 remains a release candidate until MetaEditor compile and MT5 runtime gates are confirmed.
