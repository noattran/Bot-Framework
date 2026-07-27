# M08-002-008 — LabelWidget RC1

## Mục tiêu

`CNOAT_LabelWidget` kế thừa `CNOAT_WidgetBase` RC2 và bổ sung trạng thái đặc thù của nhãn văn bản.

## Thuộc tính

- Text.
- Font name.
- Font size.
- Bold.
- Italic.
- Horizontal text alignment.
- Color token.

## Dirty semantics

Thay đổi chỉ ảnh hưởng nội dung hiển thị:

- Text.
- Color token.

=> `StateDirty`, không tăng structural revision.

Thay đổi có thể ảnh hưởng kích thước hoặc bố cục:

- Font name.
- Font size.
- Bold.
- Italic.
- Text alignment.

=> `LayoutDirty`, tăng structural revision.

## Color token

RC1 chưa lưu màu MQL5 trực tiếp. Widget lưu token như:

```text
TEXT_PRIMARY
TEXT_ACCENT
TEXT_SUCCESS
TEXT_WARNING
TEXT_MUTED
```

Theme/Renderer sẽ giải token thành màu thực ở commit sau.

## Alignment

```cpp
NOAT_LABEL_TEXT_ALIGN_LEFT
NOAT_LABEL_TEXT_ALIGN_CENTER
NOAT_LABEL_TEXT_ALIGN_RIGHT
```

## Defaults

```text
Font: Arial
Size: 10
Bold: false
Italic: false
Alignment: LEFT
Color token: TEXT_PRIMARY
```

Text rỗng được chấp nhận.

## Không thuộc phạm vi RC1

- Không tạo `OBJ_LABEL`.
- Không đo kích thước text.
- Không resolve font fallback.
- Không resolve color token.
- Không ellipsis hoặc wrapping.
- Không vertical text alignment.

## Sandbox

Sandbox kiểm tra:

- Text rỗng hợp lệ.
- Font name rỗng bị từ chối.
- Font size <= 0 bị từ chối.
- Color token rỗng bị từ chối.
- Alignment không hợp lệ bị từ chối.
- Text change không tăng revision.
- Font change tăng revision.
- 1.000 lần thay text không tăng revision.
- Label mutation và Widget mutation được log riêng.

Expected:

```text
DIRTY SEMANTICS PASS
STRESS PASS
LABEL WIDGET SANDBOX ONLINE
Label updated: ...
```

## Trạng thái

- Source: READY
- Compile: WAITING METAEDITOR
- Runtime: WAITING MT5
- Freeze: NO
