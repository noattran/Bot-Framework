# RFC-010 — Decision Trace

- **Project:** NOAT Framework
- **Architecture Version:** 1.0.0
- **Status:** Proposed Baseline
- **Milestone:** M04Z
- **Language:** Vietnamese
- **Normative keywords:** PHẢI, KHÔNG ĐƯỢC, NÊN, CÓ THỂ

> Tài liệu này là đặc tả triển khai. Mọi mã nguồn từ M05 trở đi phải tuân thủ các quy tắc bắt buộc trong tài liệu.

## 1. Mục tiêu

Giải thích chính xác vì sao BOT hành động hoặc không hành động.

## 2. Trace node

Mỗi node có:
- node_id.
- parent_id.
- stage.
- check_name.
- result.
- actual.
- expected/threshold.
- reason_code.
- message.
- timestamp.
- snapshot_id.

## 3. Ví dụ

```text
ENTRY: BLOCK
├─ Snapshot: PASS
├─ Intelligence: PASS
├─ Strategy.Barrier: PASS
├─ Strategy.RejectionCandle: WAIT
└─ Risk.MaxFloatLost: BLOCK
   actual=-1250
   limit=-1000
```

## 4. Quy tắc

- Trace không được thay đổi quyết định.
- Không ghi dữ liệu nhạy cảm không cần thiết.
- Giới hạn số node và ring buffer.
- Reason code ổn định, text có thể thay đổi.
- Dashboard và logger dùng cùng trace object.
