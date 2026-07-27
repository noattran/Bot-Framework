# RFC-007 — Strategy API

- **Project:** NOAT Framework
- **Architecture Version:** 1.0.0
- **Status:** Proposed Baseline
- **Milestone:** M04Z
- **Language:** Vietnamese
- **Normative keywords:** PHẢI, KHÔNG ĐƯỢC, NÊN, CÓ THỂ

> Tài liệu này là đặc tả triển khai. Mọi mã nguồn từ M05 trở đi phải tuân thủ các quy tắc bắt buộc trong tài liệu.

## 1. Trách nhiệm Strategy

Strategy chỉ:
- Phân tích điều kiện chiến lược.
- Quản lý state machine riêng.
- Trả về intention.
- Ghi trace chiến lược.

Strategy không:
- Gửi/đóng/sửa lệnh.
- Tính account exposure tổng thể.
- Render chart.
- Tự quản lý retry.

## 2. API đề xuất

```cpp
class INOATStrategy
{
public:
   virtual bool Initialize(const NOAT_StrategyInitContext &ctx)=0;
   virtual NOAT_StrategyResult Evaluate(const NOAT_StrategyContext &ctx)=0;
   virtual void OnTradeEvent(const NOAT_TradeEvent &event)=0;
   virtual void Reset(const ENUM_NOAT_RESET_REASON reason)=0;
   virtual void Shutdown()=0;
};
```

## 3. StrategyResult

Bao gồm:
- decision: ALLOW/WAIT/BLOCK.
- intent: NONE/OPEN/ADD/REDUCE/CLOSE/MODIFY.
- direction.
- requested volume policy.
- price constraints.
- setup id/basket id.
- expiry.
- trace.

## 4. Registry

Registry quản lý strategy identity ổn định, không phụ thuộc software version.
