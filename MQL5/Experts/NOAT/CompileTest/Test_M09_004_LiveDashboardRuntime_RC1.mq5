#property strict
#property version "1.00"
#include "../../../Include/NOAT/Integration/Dashboard/NOAT_LiveDashboardRuntime.mqh"

CNOAT_FrameworkStateAdapter g_adapter;
CNOAT_DashboardDataBinding g_binding;
CNOAT_DashboardController g_controller;
CNOAT_LiveDashboardRuntime g_runtime;
CNOAT_MetricCard g_pnl;

int OnInit()
{
   g_adapter.Initialize();
   g_binding.Initialize();
   g_controller.Initialize();
   g_controller.AddPage("OVERVIEW");
   g_pnl.Initialize("PNL","PNL",0,"USD");
   g_binding.BindMetric("PNL",g_pnl,NOAT_FIELD_FLOATING_PNL);
   g_runtime.Initialize(g_adapter,g_binding,g_controller);

   SNOAT_FrameworkSnapshot snapshot;
   NOAT_ResetFrameworkSnapshot(snapshot);
   snapshot.positions.floating_pnl=100.0;

   if(!g_runtime.Update(snapshot))
      return INIT_FAILED;

   return INIT_SUCCEEDED;
}

void OnTick(){}
void OnDeinit(const int reason)
{
   g_runtime.Shutdown();
   g_pnl.Shutdown();
   g_controller.Shutdown();
   g_binding.Shutdown();
   g_adapter.Shutdown();
}
