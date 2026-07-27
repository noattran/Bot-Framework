#property strict
#property version "1.00"

#include "../../../Include/NOAT/Presentation/Dashboard/DSL/NOAT_DashboardRuntimeRefresh.mqh"
#include "../../../Include/NOAT/Presentation/Dashboard/Components/NOAT_MetricCard.mqh"

CNOAT_DashboardBuilder g_builder;
CNOAT_DashboardAutoLayout g_layout;
CNOAT_ComponentRegistry g_registry;
CNOAT_DashboardRuntimeRefresh g_runtime;
CNOAT_MetricCard g_metric;

int OnInit()
{
   g_builder.Initialize("RUNTIME");
   g_builder.Page("OVERVIEW");
   const int page_uid=g_builder.ActivePageUid();
   g_builder.Section("MAIN");
   g_builder.MetricCard("PNL","PNL",125.5,"USD");

   SNOAT_DSLComponent descriptor;
   g_builder.GetComponentAt(0,descriptor);

   g_metric.Initialize("PNL","PNL",125.5,"USD");

   g_layout.Initialize(20,20,400,300);
   g_registry.Initialize();
   g_registry.Register(descriptor.uid,g_metric);
   g_runtime.Initialize(g_builder,g_layout,g_registry);

   if(!g_runtime.Refresh(page_uid))
      return INIT_FAILED;

   return INIT_SUCCEEDED;
}

void OnTick(){}

void OnDeinit(const int reason)
{
   g_runtime.Shutdown();
   g_metric.Shutdown();
   g_registry.Shutdown();
   g_layout.Shutdown();
   g_builder.Shutdown();
}
