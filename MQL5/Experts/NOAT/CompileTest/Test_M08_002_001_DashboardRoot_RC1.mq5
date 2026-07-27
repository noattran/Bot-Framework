#property strict
#property version   "000.801"
#property description "NOAT M08-002-001 Dashboard Root compile test"

#include "../../../Include/NOAT/Presentation/Dashboard/NOAT_Dashboard.mqh"

CNOAT_Dashboard g_dashboard;

int OnInit()
{
   if(!g_dashboard.Initialize())
      return INIT_FAILED;

   if(!g_dashboard.AddPage("OVERVIEW"))
      return INIT_FAILED;
   if(!g_dashboard.AddPage("RISK"))
      return INIT_FAILED;
   if(!g_dashboard.AddPage("DEBUG"))
      return INIT_FAILED;

   if(g_dashboard.PageCount()!=3)
      return INIT_FAILED;

   if(!g_dashboard.SetActivePage("RISK"))
      return INIT_FAILED;

   if(g_dashboard.ActivePage()!="RISK")
      return INIT_FAILED;

   if(!g_dashboard.Update())
      return INIT_FAILED;

   return INIT_SUCCEEDED;
}

void OnDeinit(const int reason)
{
   g_dashboard.Shutdown();
}

void OnTick()
{
}
