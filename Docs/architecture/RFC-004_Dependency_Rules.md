# RFC-004 — Quy tắc phụ thuộc

- **Project:** NOAT Framework
- **Architecture Version:** 1.0.0
- **Status:** Proposed Baseline
- **Milestone:** M04Z
- **Language:** Vietnamese
- **Normative keywords:** PHẢI, KHÔNG ĐƯỢC, NÊN, CÓ THỂ

> Tài liệu này là đặc tả triển khai. Mọi mã nguồn từ M05 trở đi phải tuân thủ các quy tắc bắt buộc trong tài liệu.

## 1. Ma trận phụ thuộc

| Consumer | Được phép đọc | Cấm |
|---|---|---|
| Launcher | Public Framework API | Internal engines, direct trade API |
| Strategy | Snapshot, Unified Intelligence, Strategy Context | MT5 trade API, chart API, private engines |
| Risk | Strategy Result, Snapshot, Intelligence, Risk State | Chart API, strategy internals |
| Executor | Approved Trade Request, execution state | Strategy calculations |
| Dashboard | Framework ViewModel/State | Tự tính exposure, PNL, stress |
| Logger | Events, trace, state | Can thiệp quyết định |
| Intelligence Manager | Public health objects | Trade API, chart API |

## 2. Dependency direction

Chỉ phụ thuộc xuống layer thấp hơn. Không circular include. Không callback ngược không kiểm soát.

## 3. Enforcement

- Include audit trong CI/toolkit.
- Forbidden token scan: `OrderSend`, `CTrade`, `PositionClose` ngoài Executor.
- Package audit chống overwrite.
