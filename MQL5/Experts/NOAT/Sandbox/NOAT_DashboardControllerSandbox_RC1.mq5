#property strict
#property version "1.00"
#include "../../../Include/NOAT/Integration/Dashboard/NOAT_DashboardController.mqh"

CNOAT_DashboardController g_controller;

int OnInit()
{
   g_controller.Initialize();
   g_controller.AddPage("OVERVIEW");
   g_controller.AddPage("RISK");
   g_controller.AddPage("PNL-LOST");
   g_controller.AddPage("DEBUG");

   EventSetTimer(2);

   PrintFormat(
      "M09-003 DASHBOARD CONTROLLER SANDBOX ONLINE pages=%d active=%s revision=%I64u",
      g_controller.PageCount(),
      g_controller.ActivePage(),
      g_controller.Revision()
   );

   return INIT_SUCCEEDED;
}

void OnTimer()
{
   g_controller.NextPage();

   PrintFormat(
      "M09-003 Page switched: active=%s index=%d revision=%I64u",
      g_controller.ActivePage(),
      g_controller.ActiveIndex(),
      g_controller.Revision()
   );
}

void OnChartEvent(const int id,
                  const long &lparam,
                  const double &dparam,
                  const string &sparam)
{
   g_controller.HandleChartEvent(id,lparam,dparam,sparam);
}

void OnTick(){}
void OnDeinit(const int reason){ EventKillTimer(); g_controller.Shutdown(); }
