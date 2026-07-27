#property strict
#property version "1.00"
#include "../../../Include/NOAT/Integration/Dashboard/NOAT_FrameworkStateAdapter.mqh"

CNOAT_FrameworkStateAdapter g_adapter;
ulong g_tick=0;

int OnInit()
{
   if(!g_adapter.Initialize()) return INIT_FAILED;
   EventSetTimer(2);
   Print("M09-001 FRAMEWORK STATE ADAPTER SANDBOX ONLINE");
   return INIT_SUCCEEDED;
}

void OnTimer()
{
   SNOAT_FrameworkSnapshot snapshot;
   NOAT_ResetFrameworkSnapshot(snapshot);

   snapshot.market.symbol="XAUUSD";
   snapshot.market.spread_points=(double)(10+(g_tick%20));
   snapshot.market.atr=3.5;
   snapshot.market.trend=(g_tick%2==0 ? "BULLISH" : "BEARISH");

   snapshot.positions.buy_count=(int)(g_tick%4);
   snapshot.positions.sell_count=(int)((g_tick+1)%4);
   snapshot.positions.floating_pnl=((double)((int)g_tick-3))*25.0;

   snapshot.risk.risk_load_percent=(double)((g_tick*13)%101);
   snapshot.risk.drawdown_percent=(double)((g_tick*3)%25);
   snapshot.risk.max_float_lost=-450.0;
   snapshot.risk.governor_blocked=(snapshot.risk.risk_load_percent>=90.0);

   snapshot.account.balance=10000.0;
   snapshot.account.equity=10000.0+snapshot.positions.floating_pnl;

   snapshot.engine.decision=
      (ENUM_NOAT_ENGINE_DECISION)(1+(g_tick%3));
   snapshot.engine.reason=StringFormat("Reason #%I64u",g_tick);
   snapshot.engine.trading_enabled=true;

   snapshot.telemetry.tick_id=g_tick;
   snapshot.telemetry.timestamp=TimeCurrent();

   SNOAT_DashboardState state;
   if(!g_adapter.Adapt(snapshot,state))
      return;

   PrintFormat(
      "M09-001 Adapted: tick=%I64u symbol=%s spread=%.1f trend=%s pnl=%.2f risk=%.1f decision=%s reason=%s count=%I64u",
      state.tick_id,
      state.symbol,
      state.spread_points,
      state.trend,
      state.floating_pnl,
      state.risk_load_percent,
      state.decision_text,
      state.decision_reason,
      g_adapter.AdaptCount()
   );

   g_tick++;
}

void OnTick(){}
void OnDeinit(const int reason){ EventKillTimer(); g_adapter.Shutdown(); }
