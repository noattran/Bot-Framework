# RFC-013 — Versioning và tương thích

- **Project:** NOAT Framework
- **Architecture Version:** 1.0.0
- **Status:** Proposed Baseline
- **Milestone:** M04Z
- **Language:** Vietnamese
- **Normative keywords:** PHẢI, KHÔNG ĐƯỢC, NÊN, CÓ THỂ

> Tài liệu này là đặc tả triển khai. Mọi mã nguồn từ M05 trở đi phải tuân thủ các quy tắc bắt buộc trong tài liệu.

## 1. Semantic version

- MAJOR: breaking public API.
- MINOR: backward-compatible feature.
- PATCH: backward-compatible fix.

## 2. Architecture version

Độc lập với module version. Thay đổi normative rule phải tăng architecture version.

## 3. Deprecation

- Đánh dấu deprecated ít nhất một MINOR release.
- Có replacement API và migration guide.
- Không xóa public API trong cùng MAJOR nếu không có ngoại lệ an toàn nghiêm trọng.

## 4. Compatibility matrix

Mỗi launcher công bố:
- minimum framework version.
- tested framework version.
- strategy API version.
- state schema version.
