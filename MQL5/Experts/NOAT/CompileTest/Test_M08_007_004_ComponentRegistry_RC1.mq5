#property strict
#property version "1.00"

#include "../../../Include/NOAT/Presentation/Dashboard/DSL/NOAT_ComponentRegistry.mqh"
#include "../../../Include/NOAT/Presentation/Dashboard/Components/NOAT_MetricCard.mqh"

CNOAT_ComponentRegistry g_registry;
CNOAT_MetricCard g_metric;

int OnInit()
{
   if(!g_registry.Initialize()) return INIT_FAILED;
   if(!g_metric.Initialize("PNL","PNL",125.5,"USD")) return INIT_FAILED;
   if(!g_registry.Register(100,g_metric)) return INIT_FAILED;
   if(!g_registry.ApplyRect(100,20,20,160,64)) return INIT_FAILED;
   if(g_registry.Count()!=1) return INIT_FAILED;
   return INIT_SUCCEEDED;
}

void OnTick(){}
void OnDeinit(const int reason){ g_metric.Shutdown(); g_registry.Shutdown(); }
