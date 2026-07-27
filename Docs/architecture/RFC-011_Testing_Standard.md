# RFC-011 — Chuẩn kiểm thử

- **Project:** NOAT Framework
- **Architecture Version:** 1.0.0
- **Status:** Proposed Baseline
- **Milestone:** M04Z
- **Language:** Vietnamese
- **Normative keywords:** PHẢI, KHÔNG ĐƯỢC, NÊN, CÓ THỂ

> Tài liệu này là đặc tả triển khai. Mọi mã nguồn từ M05 trở đi phải tuân thủ các quy tắc bắt buộc trong tài liệu.

## 1. Test layers

1. CompileTest.
2. RuntimeTest.
3. IntegrationTest.
4. RegressionTest.
5. Manual broker/demo test cho Executor.

## 2. PASS gate

- 0 errors.
- 0 warnings.
- Expected PASS/FAIL count rõ.
- Không phụ thuộc chart layout.
- Test deterministic.
- Log có module, version, case và final summary.

## 3. Test naming

`Test_Mxx_<Module>_RCn.mq5`

Final log:
`[Mxx-RCn][FINAL][PASS] pass=N fail=0`

## 4. Regression

Mỗi bug đã xác nhận phải có test case ngăn tái diễn.
