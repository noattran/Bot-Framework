# RFC-001 — Kiến trúc tổng thể

- **Project:** NOAT Framework
- **Architecture Version:** 1.0.0
- **Status:** Proposed Baseline
- **Milestone:** M04Z
- **Language:** Vietnamese
- **Normative keywords:** PHẢI, KHÔNG ĐƯỢC, NÊN, CÓ THỂ

> Tài liệu này là đặc tả triển khai. Mọi mã nguồn từ M05 trở đi phải tuân thủ các quy tắc bắt buộc trong tài liệu.

## 1. Layer model

```text
Launcher
  ↓
Snapshot
  ↓
Intelligence
  ↓
Policy
  ↓
Strategy
  ↓
Risk
  ↓
Trade Executor
  ↓
MT5
```

Các nhánh quan sát:
```text
StateStore → Dashboard
StateStore → Logger
Decision Pipeline → Decision Trace
```

## 2. Tick pipeline chuẩn

1. Capture immutable snapshot.
2. Update intelligence.
3. Evaluate framework policy.
4. Evaluate strategy.
5. Evaluate risk.
6. Build execution request.
7. Execute tối đa theo execution policy.
8. Commit state.
9. Render dashboard từ committed state.
10. Flush trace/log theo policy.

## 3. Quy tắc xử lý tick

- Không đóng và mở lệnh trong cùng processing pass, trừ ngoại lệ được RFC chiến lược phê duyệt rõ.
- Mỗi tick chỉ sử dụng một snapshot id.
- Module không được tự gọi lại Snapshot giữa pipeline.
- Mọi quyết định phải mang `tick_id`, `symbol`, `strategy_id`, `instance_slot`.
- Kết quả engine phải deterministic với cùng input.

## 4. Event pipeline

`OnInit`, `OnTick`, `OnTimer`, `OnTradeTransaction`, `OnChartEvent`, `OnDeinit` chỉ làm nhiệm vụ điều phối. Logic nghiệp vụ nằm trong framework module.

## 5. Fault containment

- Lỗi dashboard không được dừng execution.
- Lỗi logger không được thay đổi quyết định giao dịch.
- Snapshot invalid phải chặn entry mới.
- Executor ambiguous phải tạo trạng thái `EXECUTION_AMBIGUOUS` và không retry mù.
