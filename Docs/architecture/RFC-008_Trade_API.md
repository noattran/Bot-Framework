# RFC-008 — Trade API và Executor Contract

- **Project:** NOAT Framework
- **Architecture Version:** 1.0.0
- **Status:** Proposed Baseline
- **Milestone:** M04Z
- **Language:** Vietnamese
- **Normative keywords:** PHẢI, KHÔNG ĐƯỢC, NÊN, CÓ THỂ

> Tài liệu này là đặc tả triển khai. Mọi mã nguồn từ M05 trở đi phải tuân thủ các quy tắc bắt buộc trong tài liệu.

## 1. Single gateway

Chỉ Executor được phép include `Trade/Trade.mqh` hoặc gọi hàm giao dịch MT5.

## 2. TradeRequest

Phải có:
- request_id idempotent.
- strategy_id.
- symbol.
- instance_slot.
- action.
- side.
- volume.
- price policy.
- SL/TP policy.
- magic.
- comment metadata.
- expiry.
- risk approval token.

## 3. Validation

Executor kiểm tra:
- symbol tradable.
- volume step/min/max.
- stops level/freeze level.
- market/session.
- spread/slippage policy.
- duplicate request.
- current position/order state.
- approval còn hiệu lực.

## 4. Retry

Retry có giới hạn, phân loại lỗi transient/permanent/ambiguous. Không được gửi lại khi không xác định lệnh trước đã được broker nhận hay chưa.

## 5. MagicNumber

Magic ổn định theo:
`strategy identity + asset identity + instance slot`.
Không chứa version build.
