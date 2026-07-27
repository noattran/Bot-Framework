# Volume 3 — Framework API

Tổng hợp RFC-007 và RFC-008, đồng thời xác định contract dự kiến cho M05–M07.

## API boundary

Strategy tạo intention. Risk tạo approval. Executor tạo broker action. Không layer nào được bỏ qua.

## M05 output

`NOAT_StrategyResult`

## M06 output

`NOAT_RiskDecision` + approval token

## M07 input

Approved `NOAT_TradeRequest`
