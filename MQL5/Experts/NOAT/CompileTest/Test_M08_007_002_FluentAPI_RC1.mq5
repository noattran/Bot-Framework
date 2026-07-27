#property strict
#property version "1.00"

#include "../../../Include/NOAT/Presentation/Dashboard/DSL/NOAT_DashboardFluent.mqh"

CNOAT_DashboardFluent g_dashboard;

int OnInit()
{
   if(!g_dashboard.Initialize("NOAT_FLUENT"))
      return INIT_FAILED;

   g_dashboard
      .Page("OVERVIEW")
      .Section("MARKET")
      .MetricCard("SPREAD","Spread",15.2,"pts")
      .StatusCard("TREND","Trend",1,"PASS")
      .Section("RISK")
      .ProgressCard("RISK_LOAD","Risk Load",0,100,65);

   if(!g_dashboard.Ok())
      return INIT_FAILED;

   return INIT_SUCCEEDED;
}

void OnTick(){}
void OnDeinit(const int reason){ g_dashboard.Shutdown(); }
