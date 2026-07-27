# RFC-005 — Mô hình trạng thái

- **Project:** NOAT Framework
- **Architecture Version:** 1.0.0
- **Status:** Proposed Baseline
- **Milestone:** M04Z
- **Language:** Vietnamese
- **Normative keywords:** PHẢI, KHÔNG ĐƯỢC, NÊN, CÓ THỂ

> Tài liệu này là đặc tả triển khai. Mọi mã nguồn từ M05 trở đi phải tuân thủ các quy tắc bắt buộc trong tài liệu.

## 1. Framework lifecycle

`INIT → READY → RUNNING → WAIT/BLOCKED → RUNNING → STOPPED`

Nhánh lỗi: `* → ERROR`; nhánh khẩn cấp: `* → EMERGENCY_STOP`.

## 2. Decision severity

`ALLOW < WAIT < REDUCE < BLOCK < EMERGENCY_STOP`

Quyết định cuối là mức nghiêm ngặt nhất. Tie-break ưu tiên safety layer.

## 3. State transition rules

- Transition phải có timestamp, tick id và reason.
- Không được nhảy từ ERROR sang RUNNING nếu chưa Reset/Recover.
- `EMERGENCY_STOP` chỉ thoát khi có recovery policy hoặc thao tác người dùng hợp lệ.
- Persistent state phải có schema version.

## 4. Strategy lifecycle

`UNREGISTERED → REGISTERED → INITIALIZED → ACTIVE → PAUSED → STOPPED`

## 5. Trade request lifecycle

`CREATED → VALIDATED → APPROVED → QUEUED → SENT → CONFIRMED`
Nhánh: `REJECTED`, `EXPIRED`, `AMBIGUOUS`, `CANCELLED`.
