# M08-002-009 — ValueWidget RC1

`CNOAT_ValueWidget` kế thừa `CNOAT_WidgetBase` RC2 và quản lý giá trị số cùng chuỗi hiển thị.

Hỗ trợ: label, raw value, validity, decimals, prefix, suffix, unit, negative-sign policy, fallback text và color token.

Dirty semantics:
- Value, validity, color token → StateDirty, không tăng revision.
- Label, decimals, prefix, suffix, unit, negative sign, fallback → LayoutDirty, tăng revision.

Expected runtime:
- FORMATTING PASS
- DIRTY SEMANTICS PASS
- STRESS PASS
- VALUE WIDGET SANDBOX ONLINE

Trạng thái: chờ MetaEditor compile và MT5 runtime.
