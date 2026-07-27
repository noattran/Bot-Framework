#property strict
#property version "1.00"
#include "../../../Include/NOAT/Integration/Dashboard/NOAT_DashboardDataBinding.mqh"

CNOAT_DashboardDataBinding g_binding;
CNOAT_MetricCard g_pnl;
CNOAT_ProgressCard g_risk;
CNOAT_StatusCard g_status;

int OnInit()
{
   g_binding.Initialize();
   g_pnl.Initialize("PNL","PNL",0,"USD");
   g_risk.Initialize("RISK","Risk",0,100,0);
   g_status.Initialize("DECISION","Decision",NOAT_STATUS_WAIT,"");

   g_binding.BindMetric("PNL",g_pnl,NOAT_FIELD_FLOATING_PNL);
   g_binding.BindProgress("RISK",g_risk,NOAT_FIELD_RISK_LOAD);
   g_binding.BindStatus("DECISION",g_status);

   SNOAT_DashboardState state;
   NOAT_ResetDashboardState(state);
   state.floating_pnl=125.5;
   state.risk_load_percent=65;
   state.decision_status=1;
   state.decision_reason="Allowed";

   if(!g_binding.Update(state)) return INIT_FAILED;
   return INIT_SUCCEEDED;
}

void OnTick(){}
void OnDeinit(const int reason)
{
   g_status.Shutdown();
   g_risk.Shutdown();
   g_pnl.Shutdown();
   g_binding.Shutdown();
}
