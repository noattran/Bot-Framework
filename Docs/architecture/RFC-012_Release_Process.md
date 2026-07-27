# RFC-012 — Quy trình phát hành

- **Project:** NOAT Framework
- **Architecture Version:** 1.0.0
- **Status:** Proposed Baseline
- **Milestone:** M04Z
- **Language:** Vietnamese
- **Normative keywords:** PHẢI, KHÔNG ĐƯỢC, NÊN, CÓ THỂ

> Tài liệu này là đặc tả triển khai. Mọi mã nguồn từ M05 trở đi phải tuân thủ các quy tắc bắt buộc trong tài liệu.

## 1. Flow

`Requirement → RFC → Blueprint → Implementation → Compile → Runtime → Integration → Freeze → Git → Release`

## 2. Package rule

Package phải add-only theo mặc định. Mọi file modified/deleted phải liệt kê trong MANIFEST và có migration note.

## 3. MANIFEST

```text
ADDED
MODIFIED
DELETED
BASELINE
DEPENDENCIES
INSTALL
ROLLBACK
```

## 4. Git

- Baseline sạch trước khi unpack.
- Commit riêng cho module.
- Tag Freeze.
- Không tuyên bố PASS khi chưa có compile log từ MetaEditor.
