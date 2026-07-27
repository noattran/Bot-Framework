# RFC-000 — Hiến chương dự án

- **Project:** NOAT Framework
- **Architecture Version:** 1.0.0
- **Status:** Proposed Baseline
- **Milestone:** M04Z
- **Language:** Vietnamese
- **Normative keywords:** PHẢI, KHÔNG ĐƯỢC, NÊN, CÓ THỂ

> Tài liệu này là đặc tả triển khai. Mọi mã nguồn từ M05 trở đi phải tuân thủ các quy tắc bắt buộc trong tài liệu.

## 1. Mục đích

NOAT là framework giao dịch dùng chung cho MetaTrader 5. Các BOT cụ thể chỉ là launcher mỏng, đăng ký chiến lược và tham số; không nhân bản hạ tầng, quản trị rủi ro, thực thi lệnh, dashboard hoặc logger.

## 2. Nguyên tắc bất biến

1. **Blueprint First:** đặc tả được chốt trước khi viết mã.
2. **Single Source of Truth:** Snapshot và StateStore là nguồn dữ liệu thống nhất.
3. **Immutable per-tick snapshot:** dữ liệu của một chu kỳ xử lý không bị thay đổi giữa pipeline.
4. **Single Execution Gateway:** chỉ Trade Executor được gọi API giao dịch MT5.
5. **Public API Only:** launcher và strategy không truy cập engine nội bộ.
6. **Dashboard is a consumer:** dashboard chỉ đọc framework state, không tự tính.
7. **Fix at responsible module:** lỗi lặp lại phải sửa tại module chịu trách nhiệm.
8. **Add-only release packages:** package mới không được ghi đè module đã Freeze nếu không có migration được duyệt.
9. **Stable MagicNumber:** không phụ thuộc phiên bản phần mềm; được sinh từ strategy identity, asset identity và instance slot.
10. **Explainable decisions:** mọi PASS/WAIT/REDUCE/BLOCK/STOP phải có trace và reason.

## 3. Phạm vi v1.0

- Foundation, Snapshot, StateStore.
- Account, Exposure, Stress và Unified Intelligence.
- Strategy Framework.
- Risk Manager.
- Trade Executor.
- Dashboard nhiều page.
- Logger và Decision Trace.
- Thin launchers cho nhiều chiến lược.

## 4. Ngoài phạm vi v1.0

- Tối ưu đa luồng.
- Distributed execution.
- Cloud control plane.
- Tự động sinh strategy bằng AI tại runtime.
- Thay đổi broker API ngoài MT5.

## 5. Tiêu chí hoàn thành milestone

Một module chỉ được Freeze khi:
- Specification PASS.
- Compile PASS: 0 errors, 0 warnings.
- Runtime PASS.
- Integration PASS nếu có phụ thuộc.
- README, CHANGELOG và MANIFEST đầy đủ.
