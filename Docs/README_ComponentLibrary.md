# M08-006 — Component Library RC1

## Mục tiêu

Cung cấp lớp component cấp cao nằm trên Widget Framework.

Luồng:

```text
Dashboard
  ↓
Component
  ↓
Widget
  ↓
RenderModel
  ↓
Renderer
  ↓
ObjectManager
```

## Component đã triển khai

- TitleCard
- MetricCard
- StatusCard
- ProgressCard
- SectionHeader
- StatisticRow
- DebugItem
- DecisionItem
- InfoBanner
- WarningBanner

## Nguyên tắc

Mỗi component:

- Sở hữu các Widget con.
- Tự chia geometry cho Widget con.
- Cung cấp API nghiệp vụ cấp cao.
- Không gọi Chart Object API.
- Không phụ thuộc Renderer.
- Không phụ thuộc Theme cụ thể.

## Ví dụ

```cpp
metric.Initialize("PNL","PNL",125.50,"USD");
metric.SetRect(20,100,160,64);
metric.SetValue(-50.0);
metric.SetColorToken("TEXT_DANGER");
```

Thay vì tự tạo LabelWidget + ValueWidget + Layout + Binding.

## Trạng thái RC1

- Source: READY
- Compile: WAITING METAEDITOR
- Runtime: WAITING MT5
- Visual integration: NEXT COMMIT
- Freeze: NO

## Bước tiếp theo

M08-006-002 ComponentRenderAdapter:

```text
Component
  ↓
Widget collection
  ↓
RenderModelBuilder
  ↓
Concrete Renderer
```

để hiển thị component thật trên Chart.
