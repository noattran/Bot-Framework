#property strict
#property version "1.00"
#include "../../../Include/NOAT/Integration/Dashboard/NOAT_LegacyDashboardBridge.mqh"

CNOAT_LegacyDashboardBridge g_bridge;

int OnInit()
{
   if(!g_bridge.Initialize(NOAT_LEGACY_DASHBOARD_SHADOW))
      return INIT_FAILED;

   if(!g_bridge.IsLegacyVisible())
      return INIT_FAILED;

   if(!g_bridge.IsFrameworkVisible())
      return INIT_FAILED;

   g_bridge.SetMode(NOAT_LEGACY_DASHBOARD_PRIMARY);

   if(g_bridge.IsLegacyVisible())
      return INIT_FAILED;

   return INIT_SUCCEEDED;
}

void OnTick(){}
void OnDeinit(const int reason){ g_bridge.Shutdown(); }
