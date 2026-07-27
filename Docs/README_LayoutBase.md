# M08-002-005 — LayoutBase RC2

## Lỗi đã sửa

RC1 dùng cùng một giá trị âm cho hai khái niệm:

```cpp
AUTO
UNBOUNDED
```

Khi preferred size dùng `AUTO`, validation nhầm thành `UNBOUNDED` và Sandbox dừng với:

```text
Preferred size must be AUTO or non-negative
```

RC2 loại bỏ hoàn toàn cách nhồi mode và value vào cùng một số nguyên.

## Size Policy mới

Mỗi chiều có policy riêng:

```cpp
SNOAT_LayoutSizePolicy
{
   mode;
   value;
}
```

Các mode:

```cpp
NOAT_LAYOUT_SIZE_MODE_FIXED
NOAT_LAYOUT_SIZE_MODE_AUTO
NOAT_LAYOUT_SIZE_MODE_FILL
```

Quy tắc:

- `FIXED`: value phải không âm.
- `AUTO`: value phải bằng 0.
- `FILL`: value phải bằng 0.

Ví dụ:

```cpp
layout.SetItemPreferredSize(
   uid,
   NOAT_LAYOUT_SIZE_MODE_AUTO, 0,
   NOAT_LAYOUT_SIZE_MODE_FIXED, 24
);
```

## Maximum Size

Maximum size được tách khỏi size mode:

```cpp
SetItemMaxSize(uid,
               width,
               height,
               width_unbounded,
               height_unbounded);
```

Không còn sentinel integer âm.

## API chính

```cpp
SetItemWidthPolicy()
SetItemHeightPolicy()
SetItemPreferredSize()
SetItemMinSize()
SetItemMaxSize()
```

## Sandbox

Sandbox kiểm tra:

- AUTO width + FIXED height.
- FIXED không chấp nhận giá trị âm.
- AUTO/FILL không chấp nhận value khác 0.
- State refresh 1.000 vòng không tăng revision.
- Item policies đọc lại đúng qua `GetItem()`.

Expected:

```text
SIZE POLICY PASS width=AUTO height=FIXED(22)
STRESS PASS
LAYOUTBASE SANDBOX ONLINE
```

## Trạng thái

- Source: READY
- Compile: WAITING METAEDITOR
- Runtime: WAITING MT5
- Freeze: NO
