# M08-002-007 — HorizontalLayout RC1

## Mục tiêu

`CNOAT_HorizontalLayout` kế thừa `CNOAT_LayoutBase` RC2 và hiện thực hóa thuật toán bố cục theo chiều ngang.

## Chính sách chiều rộng

- `FIXED`: dùng giá trị cố định, sau đó clamp theo min/max.
- `AUTO`: RC1 dùng `min_width` làm kích thước nội tại tạm thời.
- `FILL`: bắt đầu từ `min_width`, sau đó nhận phần không gian còn lại theo `weight`.

Nếu FILL có weight bằng 0, RC1 coi weight hiệu dụng là 1.

## Chính sách chiều dọc

- `STRETCH` hoặc height mode `FILL`: dùng toàn bộ content height.
- Height `FIXED`: dùng giá trị cố định.
- Height `AUTO`: RC1 dùng `min_height`.
- `START`, `CENTER`, `END` xác định vị trí y.
- Height luôn được clamp theo min/max và không vượt content height.

## Visibility và Enabled

- `visible=false`: không chiếm chỗ; assigned rect được reset về 0.
- `enabled=false`: vẫn chiếm chỗ.

## Overflow RC1

Khi tổng kích thước tối thiểu vượt content width:

- Không tạo width âm.
- Không cho item vượt content bounds.
- Item sau có thể nhận width bằng 0.
- `HasOverflow()` trả về true.

## Diagnostics

```cpp
HasOverflow()
UsedWidth()
ContentWidth()
```

## Sandbox

Sandbox kiểm tra:

- FIXED, AUTO và FILL width.
- FILL theo weight 1:2.
- Min/max constraint.
- START/CENTER/END/STRETCH theo chiều dọc.
- Hidden item không chiếm chỗ.
- Không overlap.
- Không vượt content bounds.
- Không có kích thước âm.
- 1.000 lần reflow cho kết quả deterministic.

Expected:

```text
INITIAL LAYOUT PASS
DETERMINISM PASS
HORIZONTAL LAYOUT SANDBOX ONLINE
Horizontal updated: ...
```

## Trạng thái

- Source: READY
- Compile: WAITING METAEDITOR
- Runtime: WAITING MT5
- Freeze: NO
