# RFC-006 — Pipeline quyết định

- **Project:** NOAT Framework
- **Architecture Version:** 1.0.0
- **Status:** Proposed Baseline
- **Milestone:** M04Z
- **Language:** Vietnamese
- **Normative keywords:** PHẢI, KHÔNG ĐƯỢC, NÊN, CÓ THỂ

> Tài liệu này là đặc tả triển khai. Mọi mã nguồn từ M05 trở đi phải tuân thủ các quy tắc bắt buộc trong tài liệu.

## 1. Kết quả chuẩn

Mỗi stage trả:
- status.
- severity.
- reason_code.
- reason_text.
- confidence nếu có.
- recommended_action.
- trace nodes.
- input snapshot id.

## 2. Pipeline

```text
Framework Policy
  ↓
Strategy Evaluation
  ↓
Risk Evaluation
  ↓
Execution Validation
```

## 3. Stop rules

- `EMERGENCY_STOP`: dừng pipeline và phát sự kiện khẩn cấp.
- `BLOCK`: không tạo execution request.
- `WAIT`: giữ setup nhưng chưa giao dịch.
- `REDUCE`: chỉ cho phép hành động giảm exposure.
- `ALLOW`: tiếp tục sang stage kế tiếp.

## 4. Determinism

Cùng snapshot + context + persistent state phải cho cùng kết quả, ngoại trừ trường thời gian/transaction được khai báo rõ.
