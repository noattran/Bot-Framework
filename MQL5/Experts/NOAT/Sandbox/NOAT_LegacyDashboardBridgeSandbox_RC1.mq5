#property strict
#property version "1.00"
#include "../../../Include/NOAT/Integration/Dashboard/NOAT_LegacyDashboardBridge.mqh"

CNOAT_LegacyDashboardBridge g_bridge;
int g_step=0;

int OnInit()
{
   if(!g_bridge.Initialize(NOAT_LEGACY_DASHBOARD_SHADOW))
      return INIT_FAILED;

   EventSetTimer(3);

   PrintFormat(
      "M09-005 LEGACY DASHBOARD BRIDGE SANDBOX ONLINE mode=%d legacy=%s framework=%s switches=%I64u",
      (int)g_bridge.Mode(),
      g_bridge.IsLegacyVisible() ? "true" : "false",
      g_bridge.IsFrameworkVisible() ? "true" : "false",
      g_bridge.SwitchCount()
   );

   return INIT_SUCCEEDED;
}

void OnTimer()
{
   ENUM_NOAT_LEGACY_DASHBOARD_MODE mode;

   if(g_step%3==0)
      mode=NOAT_LEGACY_DASHBOARD_SHADOW;
   else if(g_step%3==1)
      mode=NOAT_LEGACY_DASHBOARD_PRIMARY;
   else
      mode=NOAT_LEGACY_DASHBOARD_DISABLED;

   g_bridge.SetMode(mode);

   PrintFormat(
      "M09-005 Bridge switched: mode=%d legacy=%s framework=%s switches=%I64u",
      (int)g_bridge.Mode(),
      g_bridge.IsLegacyVisible() ? "true" : "false",
      g_bridge.IsFrameworkVisible() ? "true" : "false",
      g_bridge.SwitchCount()
   );

   g_step++;
}

void OnTick(){}
void OnDeinit(const int reason){ EventKillTimer(); g_bridge.Shutdown(); }
