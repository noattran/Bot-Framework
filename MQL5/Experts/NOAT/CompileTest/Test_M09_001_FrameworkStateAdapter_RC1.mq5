#property strict
#property version "1.00"
#include "../../../Include/NOAT/Integration/Dashboard/NOAT_FrameworkStateAdapter.mqh"

CNOAT_FrameworkStateAdapter g_adapter;

int OnInit()
{
   if(!g_adapter.Initialize()) return INIT_FAILED;

   SNOAT_FrameworkSnapshot snapshot;
   NOAT_ResetFrameworkSnapshot(snapshot);
   snapshot.market.symbol="XAUUSD";
   snapshot.market.spread_points=15.2;
   snapshot.engine.decision=NOAT_ENGINE_DECISION_PASS;
   snapshot.engine.reason="Entry allowed";

   SNOAT_DashboardState state;
   if(!g_adapter.Adapt(snapshot,state)) return INIT_FAILED;
   if(state.symbol!="XAUUSD") return INIT_FAILED;
   if(state.decision_text!="PASS") return INIT_FAILED;

   return INIT_SUCCEEDED;
}

void OnTick(){}
void OnDeinit(const int reason){ g_adapter.Shutdown(); }
