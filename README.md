# NOAT M10 RC2 — End-to-End Presentation Verification

## Mục tiêu

RC2 thay thế renderer thủ công của RC1 bằng pipeline hoàn chỉnh:

```text
MT5 Real State
      ↓
Framework Snapshot
      ↓
Dashboard Composer
      ↓
Fluent Dashboard DSL
      ↓
Component Library
      ↓
AutoLayout
      ↓
RenderModel
      ↓
Theme-aware Renderer
      ↓
ObjectManager Cache
      ↓
MT5 Chart Objects
```

## Thành phần

- `CNOAT_M10RC2_StateAdapter`: đọc trạng thái MT5 thật.
- `CNOAT_M10RC2_DashboardBuilder`: Fluent DSL.
- Component Library:
  - Title
  - Metric
  - Status
  - Progress
  - Text
- `CNOAT_M10RC2_AutoLayout`: bố trí card hai cột.
- `CNOAT_M10RC2_RenderModel`: mô hình render trung gian.
- `CNOAT_M10RC2_Theme`: DARK/LIGHT.
- `CNOAT_M10RC2_Renderer`: renderer theo component.
- `CNOAT_M10RC2_ObjectManager`: reuse, hide và cleanup object.
- `CNOAT_M10RC2_Runtime`: host end-to-end.

## EA để test

```text
MQL5/Experts/NOAT/M10/NOAT_M10_RC2_PresentationVerification.mq5
```

## Phím điều khiển

```text
TAB  Next page
F1   OVERVIEW
F2   RISK
F3   PNL-LOST
F4   DEBUG
T    DARK/LIGHT
R    Reset profiler, Max Float Lost và Max Floating PNL
```

## Các sửa lỗi RC1

1. Không còn render `Label` rỗng.
2. Component không dùng được ẩn bằng `OBJ_NO_PERIODS`.
3. Footer có panel riêng, không chồng vào component.
4. `R` không còn xung đột với mã phím `F3`.
5. UI chuyển sang card-based NOAT style.
6. DEBUG bổ sung:
   - Decision và reason.
   - Gate trace.
   - Snapshot/build/layout/render revisions.
   - Snapshot/build/layout/render timing.
   - Average/peak render.
   - Frame interval và FPS.
   - Render/skip counters.
   - Object visible/hidden.
   - Label/panel counts.
7. Page được dựng qua DSL, Component Library, AutoLayout và RenderModel.

## Stress Test

Đặt:

```text
InpStressIterationsPerUpdate = 25
```

DEBUG page phải cho thấy:

- Skip count tăng nhanh.
- Skip percent cao.
- Object creates ổn định sau lần dựng đầu.
- Object total không tăng vô hạn.

## Tiêu chí PASS

- Compile EA, CompileTest và Sandbox không lỗi.
- Dashboard hiện ngay.
- Bốn page hiển thị card đúng vị trí.
- Không còn chữ `Label` hoặc footer chồng.
- Chuyển page/theme không làm số object create tăng liên tục.
- Max Float Lost hoạt động.
- DEBUG có đầy đủ pipeline profiler.
- Khi tháo EA, object prefix `NOAT_M10RC2_` được xóa.


##Presentation Framework

###Status

- Stable
- Version: 1.0.0
- Freeze Date:2026-07
- Compatibility: NOAT Platform >=1.0