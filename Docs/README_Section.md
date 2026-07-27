# M08-002-003 — Section RC2

RC2 sửa hai vấn đề:

- `#property version` dùng `1.00`, không còn warning Market.
- Tách `StateDirty` và `LayoutDirty`.

`Revision()` chỉ tăng khi layout/cấu trúc thay đổi:
- Add/Remove Widget
- Enable/Disable Widget
- Show/Hide Section
- MarkLayoutDirty

`Revision()` không tăng khi:
- Activate/Deactivate
- MarkStateDirty
- Update/Render/Tick

`MarkDirty()` được giữ để tương thích RC1 và ánh xạ sang `MarkStateDirty()`.

Trạng thái: chờ MetaEditor compile và MT5 runtime.
