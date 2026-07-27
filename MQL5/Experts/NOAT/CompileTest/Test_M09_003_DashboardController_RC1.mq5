#property strict
#property version "1.00"
#include "../../../Include/NOAT/Integration/Dashboard/NOAT_DashboardController.mqh"

CNOAT_DashboardController g_controller;

int OnInit()
{
   g_controller.Initialize();
   g_controller.AddPage("OVERVIEW");
   g_controller.AddPage("RISK");
   g_controller.AddPage("DEBUG");

   if(g_controller.ActivePage()!="OVERVIEW")
      return INIT_FAILED;

   g_controller.NextPage();

   if(g_controller.ActivePage()!="RISK")
      return INIT_FAILED;

   return INIT_SUCCEEDED;
}

void OnTick(){}
void OnDeinit(const int reason){ g_controller.Shutdown(); }
