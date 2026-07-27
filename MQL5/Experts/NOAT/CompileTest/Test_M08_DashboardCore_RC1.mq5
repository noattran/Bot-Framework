#property strict
#property version "8.001"
#property description "NOAT M08-001 Dashboard Core compile test"

#include "../../../Include/NOAT/Presentation/Dashboard/NOAT_DashboardCore.mqh"

CNOAT_DashboardCore g_dashboard;

int OnInit()
  {
   string error="";
   if(!g_dashboard.Initialize(ChartID(),"M08_COMPILE","NOAT DASHBOARD CORE",error))
     {
      Print("M08 compile test init failed: ",error);
      return INIT_FAILED;
     }
   if(!g_dashboard.RegisterPage("OVERVIEW","OVERVIEW",error)) return INIT_FAILED;
   if(!g_dashboard.RegisterPage("RISK","RISK",error)) return INIT_FAILED;
   if(!g_dashboard.RegisterPage("PNL_LOST","PNL-LOST",error)) return INIT_FAILED;
   if(!g_dashboard.RegisterPage("DEBUG","DEBUG",error)) return INIT_FAILED;
   if(!g_dashboard.UpsertRow("OVERVIEW","status","Status","ONLINE",error,clrLime)) return INIT_FAILED;
   g_dashboard.Render(true);
   return INIT_SUCCEEDED;
  }

void OnDeinit(const int reason)
  {
   g_dashboard.Shutdown();
  }

void OnChartEvent(const int id,const long &lparam,const double &dparam,const string &sparam)
  {
   g_dashboard.HandleChartEvent(id,sparam);
  }
