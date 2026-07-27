# Volume 1 — Framework Architecture

Tài liệu tổng hợp normative:
- RFC-000 Hiến chương dự án
- RFC-001 Kiến trúc tổng thể
- RFC-004 Dependency Rules
- RFC-005 State Model
- RFC-006 Decision Pipeline

## Architecture baseline

```text
Launcher
  → Snapshot
  → Intelligence
  → Policy
  → Strategy
  → Risk
  → Executor
  → MT5

StateStore → Dashboard
Decision Pipeline → Trace → Logger
```

## Bất biến kiến trúc

Immutable snapshot; single execution gateway; public API only; dashboard consumer-only; stable magic; deterministic stage; no circular dependency.
