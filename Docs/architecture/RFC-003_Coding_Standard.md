# RFC-003 — Chuẩn mã nguồn MQL5

- **Project:** NOAT Framework
- **Architecture Version:** 1.0.0
- **Status:** Proposed Baseline
- **Milestone:** M04Z
- **Language:** Vietnamese
- **Normative keywords:** PHẢI, KHÔNG ĐƯỢC, NÊN, CÓ THỂ

> Tài liệu này là đặc tả triển khai. Mọi mã nguồn từ M05 trở đi phải tuân thủ các quy tắc bắt buộc trong tài liệu.

## 1. Naming

- File: `NOAT_<Name>.mqh`
- Class: `CNOAT<Name>`
- Enum: `ENUM_NOAT_<NAME>`
- Struct: `NOAT_<Name>`
- Input: `Inp<Name>`
- Private member: `m_<name>`
- Global framework state chỉ dùng khi bất khả kháng: `g_<name>`

## 2. Style

- Một trách nhiệm chính cho mỗi class.
- Hàm ngắn, rõ precondition/postcondition.
- Không hidden side effect trong getter.
- Không duplicate calculation đã có trong snapshot/state.
- Mọi numeric threshold phải có đơn vị trong tên hoặc tài liệu.

## 3. Error handling

- Không nuốt lỗi.
- Trả về structured result thay vì chỉ `bool` nếu cần reason.
- MT5 error code phải được capture ngay sau call.
- Không retry vô hạn.
- Không dùng `ExpertRemove()` trong framework runtime.

## 4. Version

MQL5 `#property version` dùng định dạng phù hợp Market, ví dụ `1.000`; semantic version đầy đủ lưu trong constant và tài liệu.
