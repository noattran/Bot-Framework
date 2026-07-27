# RFC-002 — Chuẩn module

- **Project:** NOAT Framework
- **Architecture Version:** 1.0.0
- **Status:** Proposed Baseline
- **Milestone:** M04Z
- **Language:** Vietnamese
- **Normative keywords:** PHẢI, KHÔNG ĐƯỢC, NÊN, CÓ THỂ

> Tài liệu này là đặc tả triển khai. Mọi mã nguồn từ M05 trở đi phải tuân thủ các quy tắc bắt buộc trong tài liệu.

## 1. Design Contract bắt buộc

Mỗi module phải công bố:

- Purpose.
- Responsibilities.
- Public API.
- Inputs/outputs.
- Allowed dependencies.
- Forbidden dependencies.
- State ownership.
- Error model.
- Compile/runtime criteria.
- Extension points.

## 2. Cấu trúc thư mục chuẩn

```text
MQL5/Include/NOAT/<Area>/<Module>/
  NOAT_<Module>Types.mqh
  NOAT_<Module>.mqh
  Internal/...
Experts/NOAT/CompileTest/
Experts/NOAT/RuntimeTest/
Docs/
MANIFEST.txt
```

## 3. Public và Internal

- File public không expose implementation detail.
- `Internal/` không được include từ launcher.
- Public types phải backward-compatible trong cùng major version.
- Không dùng biến global mutable xuyên module.

## 4. State ownership

Mỗi state chỉ có một owner. Module khác được đọc qua API hoặc snapshot; không ghi trực tiếp.

## 5. Freeze criteria

- API documented.
- Dependency scan PASS.
- CompileTest PASS.
- RuntimeTest PASS.
- Không sửa file Freeze ngoài MANIFEST.
