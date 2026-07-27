# M08-002-006 — VerticalLayout RC1

## Mục tiêu

`CNOAT_VerticalLayout` kế thừa `CNOAT_LayoutBase` RC2 và hiện thực hóa thuật toán bố cục theo chiều dọc.

## Chính sách chiều cao

- `FIXED`: dùng giá trị cố định, sau đó clamp theo min/max.
- `AUTO`: RC1 dùng `min_height` làm kích thước nội tại tạm thời.
- `FILL`: bắt đầu từ `min_height`, sau đó nhận phần không gian còn lại theo `weight`.

Nếu FILL có weight bằng 0, RC1 coi weight hiệu dụng là 1.

## Chính sách chiều ngang

- `STRETCH` hoặc width mode `FILL`: dùng toàn bộ content width.
- Width `FIXED`: dùng giá trị cố định.
- Width `AUTO`: RC1 dùng `min_width`.
- `START`, `CENTER`, `END` xác định vị trí x.
- Width luôn được clamp theo min/max và không vượt content width.

## Visibility và Enabled

- `visible=false`: không chiếm chỗ; assigned rect được reset về 0.
- `enabled=false`: vẫn chiếm chỗ, vì enabled là state chứ không phải structure.

## Overflow RC1

Khi tổng kích thước tối thiểu vượt content height:

- Không tạo chiều cao âm.
- Không cho item vượt khỏi content bounds.
- Item sau có thể nhận height bằng 0.
- `HasOverflow()` trả về true.

RC1 chưa có scroll hoặc shrink priority.

## Diagnostics

```cpp
HasOverflow()
UsedHeight()
ContentHeight()
```

## Sandbox

Sandbox kiểm tra:

- FIXED, AUTO và FILL.
- FILL theo weight 1:2.
- Min/max constraint.
- START/CENTER/END/STRETCH.
- Hidden item không chiếm chỗ.
- Không overlap.
- Không vượt content bounds.
- Không có kích thước âm.
- 1.000 lần reflow cho kết quả deterministic.

Expected:

```text
INITIAL LAYOUT PASS
DETERMINISM PASS
VERTICAL LAYOUT SANDBOX ONLINE
Vertical updated: ...
```

## Trạng thái

- Source: READY
- Compile: WAITING METAEDITOR
- Runtime: WAITING MT5
- Freeze: NO
