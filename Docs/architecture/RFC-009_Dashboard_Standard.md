# RFC-009 — Chuẩn Dashboard

- **Project:** NOAT Framework
- **Architecture Version:** 1.0.0
- **Status:** Proposed Baseline
- **Milestone:** M04Z
- **Language:** Vietnamese
- **Normative keywords:** PHẢI, KHÔNG ĐƯỢC, NÊN, CÓ THỂ

> Tài liệu này là đặc tả triển khai. Mọi mã nguồn từ M05 trở đi phải tuân thủ các quy tắc bắt buộc trong tài liệu.

## 1. Pages bắt buộc

- OVERVIEW.
- RISK.
- PNL-LOST.
- DEBUG.
- LOG hoặc SYSTEM tùy launcher.

## 2. Metric bắt buộc

- Framework/strategy version.
- Symbol, timeframe, status.
- Spread.
- Balance, equity, free margin, margin level.
- Buy/sell lot và order count.
- Floating PNL, realized PNL.
- Max PNL.
- **Max Float Lost**.
- Unified Intelligence decision.
- Risk decision.
- Last execution state.

## 3. Quy tắc render

- Page manager persistent; không reset page trên tick.
- Reuse chart objects; không delete/recreate toàn bộ mỗi tick.
- Update theo diff hoặc timer.
- Font đủ lớn, không chồng chữ, không flicker.
- Dashboard chỉ đọc ViewModel/StateStore.
- Mỗi symbol có page hoặc section riêng khi multi-symbol.

## 4. DEBUG page

Phải hiển thị:
- stage.
- PASS/WAIT/REDUCE/BLOCK.
- reason.
- actual value.
- threshold.
- next condition/check.
