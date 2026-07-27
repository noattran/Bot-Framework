#property strict
#property version "1.00"
#include "../../../Include/NOAT/Integration/Dashboard/NOAT_LiveDashboardRuntime.mqh"

CNOAT_FrameworkStateAdapter g_adapter;
CNOAT_DashboardDataBinding g_binding;
CNOAT_DashboardController g_controller;
CNOAT_LiveDashboardRuntime g_runtime;

CNOAT_MetricCard g_pnl;
CNOAT_MetricCard g_spread;
CNOAT_ProgressCard g_risk;
CNOAT_StatusCard g_decision;

ulong g_step=0;

int OnInit()
{
   g_adapter.Initialize();
   g_binding.Initialize();
   g_controller.Initialize();

   g_controller.AddPage("OVERVIEW");
   g_controller.AddPage("RISK");
   g_controller.AddPage("DEBUG");

   g_pnl.Initialize("PNL","PNL",0,"USD");
   g_spread.Initialize("SPREAD","Spread",0,"pts");
   g_risk.Initialize("RISK","Risk Load",0,100,0);
   g_decision.Initialize("DECISION","Decision",NOAT_STATUS_WAIT,"");

   g_binding.BindMetric("PNL",g_pnl,NOAT_FIELD_FLOATING_PNL);
   g_binding.BindMetric("SPREAD",g_spread,NOAT_FIELD_SPREAD);
   g_binding.BindProgress("RISK",g_risk,NOAT_FIELD_RISK_LOAD);
   g_binding.BindStatus("DECISION",g_decision);

   g_runtime.Initialize(g_adapter,g_binding,g_controller);

   EventSetTimer(2);
   Print("M09-004 LIVE DASHBOARD RUNTIME SANDBOX ONLINE");
   return INIT_SUCCEEDED;
}

void OnTimer()
{
   SNOAT_FrameworkSnapshot snapshot;
   NOAT_ResetFrameworkSnapshot(snapshot);

   snapshot.market.symbol="XAUUSD";
   snapshot.market.spread_points=(double)((g_step*7)%30);
   snapshot.positions.floating_pnl=((double)((int)g_step-4))*25.0;
   snapshot.risk.risk_load_percent=(double)((g_step*13)%101);
   snapshot.engine.decision=
      (ENUM_NOAT_ENGINE_DECISION)(1+(g_step%3));
   snapshot.engine.reason=StringFormat("Reason #%I64u",g_step);
   snapshot.telemetry.tick_id=g_step;
   snapshot.telemetry.timestamp=TimeCurrent();

   if(!g_runtime.Update(snapshot))
      return;

   PrintFormat(
      "M09-004 Runtime tick=%I64u page=%s pnl=%.2f spread=%.1f risk=%.1f decision=%s refresh=%I64u",
      g_runtime.TickCount(),
      g_runtime.ActivePage(),
      g_runtime.State().floating_pnl,
      g_runtime.State().spread_points,
      g_runtime.State().risk_load_percent,
      g_runtime.State().decision_text,
      g_runtime.RefreshCount()
   );

   if(g_step%3==2)
      g_controller.NextPage();

   g_step++;
}

void OnChartEvent(const int id,
                  const long &lparam,
                  const double &dparam,
                  const string &sparam)
{
   g_runtime.HandleChartEvent(id,lparam,dparam,sparam);
}

void OnTick(){}
void OnDeinit(const int reason)
{
   EventKillTimer();
   g_runtime.Shutdown();
   g_decision.Shutdown();
   g_risk.Shutdown();
   g_spread.Shutdown();
   g_pnl.Shutdown();
   g_controller.Shutdown();
   g_binding.Shutdown();
   g_adapter.Shutdown();
}
