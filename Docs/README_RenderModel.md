# M08-004-006 — RenderModel RC1

## Mục tiêu

Tách dữ liệu hiển thị cuối cùng khỏi Widget và Renderer.

Luồng mới:

```text
Widget
  ↓
RenderModelBuilder
  ↓
RenderModel
  ↓
Renderer
  ↓
ObjectManager
  ↓
Chart
```

## Thành phần

- `SNOAT_RenderModelMeta`
- `SNOAT_RenderRect`
- `SNOAT_RenderTextStyle`
- `SNOAT_LabelRenderModel`
- `SNOAT_ValueRenderModel`
- `SNOAT_StatusRenderModel`
- `SNOAT_ProgressRenderModel`
- `CNOAT_RenderModelBuilder`

## Nguyên tắc

RenderModel là dữ liệu immutable-by-convention:

- Không có setter.
- Không gọi Widget API.
- Không gọi Chart Object API.
- Không sở hữu Widget.
- Không sở hữu Renderer.

Builder đọc Widget và sinh dữ liệu hiển thị hoàn chỉnh.

## Builder hiện xử lý

### Label

- Padding.
- Alignment conversion.
- Font/style.
- Color token resolution.
- Approximate ellipsis.
- Clipped diagnostic.

### Value

- Label/value style.
- USD thành `$value`.
- Percent không có khoảng trắng.
- Unit formatting.
- Valid/fallback state.
- Left/right alignment.

### Status

- Background theo trạng thái.
- Border.
- ASCII-safe icon.
- Status text.
- Message text.
- Two-line coordinates.

### Progress

- Track/fill geometry.
- Fill width.
- Threshold colors.
- Percentage text.
- Separate text position.

## Sandbox

Kiểm tra:

- Build đủ bốn model.
- Formatting đúng.
- Ellipsis diagnostic.
- Status/icon mapping.
- Progress geometry.
- 1.000 vòng build.
- Builder không thay đổi structural revision của Widget.

Expected:

```text
MODEL CONTRACT PASS
STRESS PASS
RENDER MODEL SANDBOX ONLINE
Models built: ...
```

## Phạm vi RC1

Renderer RC2 hiện vẫn đọc Widget trực tiếp để giữ từng commit độc lập.

Sau khi RenderModel RC1 PASS, renderer có thể chuyển sang overload:

```cpp
Render(SNOAT_LabelRenderModel &model)
```

mà không phải thay đổi Widget hoặc Builder.

## Trạng thái

- Source: READY
- Compile: WAITING METAEDITOR
- Runtime: WAITING MT5
- Freeze: NO
