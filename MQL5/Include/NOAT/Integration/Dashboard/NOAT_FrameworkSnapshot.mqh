#ifndef __NOAT_FRAMEWORK_SNAPSHOT_MQH__
#define __NOAT_FRAMEWORK_SNAPSHOT_MQH__

enum ENUM_NOAT_ENGINE_DECISION
{
   NOAT_ENGINE_DECISION_UNKNOWN=0,
   NOAT_ENGINE_DECISION_PASS,
   NOAT_ENGINE_DECISION_WAIT,
   NOAT_ENGINE_DECISION_BLOCK
};

struct SNOAT_MarketSnapshot
{
   string symbol;
   double bid;
   double ask;
   double spread_points;
   double atr;
   string trend;
};

struct SNOAT_PositionSnapshot
{
   int buy_count;
   int sell_count;
   double buy_lots;
   double sell_lots;
   double floating_pnl;
};

struct SNOAT_RiskSnapshot
{
   double risk_load_percent;
   double drawdown_percent;
   double max_float_lost;
   bool governor_blocked;
};

struct SNOAT_AccountSnapshot
{
   double balance;
   double equity;
   double margin;
   double free_margin;
};

struct SNOAT_EngineSnapshot
{
   ENUM_NOAT_ENGINE_DECISION decision;
   string reason;
   bool trading_enabled;
   bool spread_allowed;
};

struct SNOAT_TelemetrySnapshot
{
   ulong tick_id;
   datetime timestamp;
   ulong event_count;
   ulong error_count;
};

struct SNOAT_FrameworkSnapshot
{
   SNOAT_MarketSnapshot market;
   SNOAT_PositionSnapshot positions;
   SNOAT_RiskSnapshot risk;
   SNOAT_AccountSnapshot account;
   SNOAT_EngineSnapshot engine;
   SNOAT_TelemetrySnapshot telemetry;
};

void NOAT_ResetFrameworkSnapshot(SNOAT_FrameworkSnapshot &snapshot)
{
   snapshot.market.symbol="";
   snapshot.market.bid=0.0;
   snapshot.market.ask=0.0;
   snapshot.market.spread_points=0.0;
   snapshot.market.atr=0.0;
   snapshot.market.trend="UNKNOWN";

   snapshot.positions.buy_count=0;
   snapshot.positions.sell_count=0;
   snapshot.positions.buy_lots=0.0;
   snapshot.positions.sell_lots=0.0;
   snapshot.positions.floating_pnl=0.0;

   snapshot.risk.risk_load_percent=0.0;
   snapshot.risk.drawdown_percent=0.0;
   snapshot.risk.max_float_lost=0.0;
   snapshot.risk.governor_blocked=false;

   snapshot.account.balance=0.0;
   snapshot.account.equity=0.0;
   snapshot.account.margin=0.0;
   snapshot.account.free_margin=0.0;

   snapshot.engine.decision=NOAT_ENGINE_DECISION_UNKNOWN;
   snapshot.engine.reason="";
   snapshot.engine.trading_enabled=false;
   snapshot.engine.spread_allowed=false;

   snapshot.telemetry.tick_id=0;
   snapshot.telemetry.timestamp=0;
   snapshot.telemetry.event_count=0;
   snapshot.telemetry.error_count=0;
}

#endif
