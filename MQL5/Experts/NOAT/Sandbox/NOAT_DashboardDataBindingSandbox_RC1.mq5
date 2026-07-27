#property strict
#property version "1.00"
#include "../../../Include/NOAT/Integration/Dashboard/NOAT_DashboardDataBinding.mqh"

CNOAT_DashboardDataBinding g_binding;
CNOAT_MetricCard g_pnl;
CNOAT_MetricCard g_spread;
CNOAT_ProgressCard g_risk;
CNOAT_StatusCard g_status;
ulong g_step=0;

int OnInit()
{
   g_binding.Initialize();

   g_pnl.Initialize("PNL","PNL",0,"USD");
   g_spread.Initialize("SPREAD","Spread",0,"pts");
   g_risk.Initialize("RISK","Risk Load",0,100,0);
   g_status.Initialize("DECISION","Decision",NOAT_STATUS_WAIT,"");

   g_binding.BindMetric("PNL",g_pnl,NOAT_FIELD_FLOATING_PNL);
   g_binding.BindMetric("SPREAD",g_spread,NOAT_FIELD_SPREAD);
   g_binding.BindProgress("RISK",g_risk,NOAT_FIELD_RISK_LOAD);
   g_binding.BindStatus("DECISION",g_status);

   EventSetTimer(2);
   PrintFormat(
      "M09-002 DATA BINDING SANDBOX ONLINE bindings=%d",
      g_binding.BindingCount()
   );
   return INIT_SUCCEEDED;
}

void OnTimer()
{
   SNOAT_DashboardState state;
   NOAT_ResetDashboardState(state);

   state.floating_pnl=((double)((int)g_step-4))*25.0;
   state.spread_points=(double)((g_step*7)%30);
   state.risk_load_percent=(double)((g_step*13)%101);
   state.decision_status=1+(int)(g_step%3);
   state.decision_reason=StringFormat("Reason #%I64u",g_step);

   g_binding.Update(state);
   g_binding.Update(state); // second call should skip all

   PrintFormat(
      "M09-002 Bound: pnl=%.2f spread=%.1f risk=%.1f status=%d updates=%I64u skipped=%I64u",
      state.floating_pnl,
      state.spread_points,
      state.risk_load_percent,
      state.decision_status,
      g_binding.UpdateCount(),
      g_binding.SkipCount()
   );

   g_step++;
}

void OnTick(){}
void OnDeinit(const int reason)
{
   EventKillTimer();
   g_status.Shutdown();
   g_risk.Shutdown();
   g_spread.Shutdown();
   g_pnl.Shutdown();
   g_binding.Shutdown();
}
