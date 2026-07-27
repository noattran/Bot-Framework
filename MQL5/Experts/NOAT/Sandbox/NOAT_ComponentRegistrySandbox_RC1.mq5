#property strict
#property version "1.00"

#include "../../../Include/NOAT/Presentation/Dashboard/DSL/NOAT_ComponentRegistry.mqh"
#include "../../../Include/NOAT/Presentation/Dashboard/Components/NOAT_ComponentLibrary.mqh"

CNOAT_ComponentRegistry g_registry;
CNOAT_TitleCard g_title;
CNOAT_MetricCard g_metric;
CNOAT_StatusCard g_status;
CNOAT_ProgressCard g_progress;

int OnInit()
{
   g_registry.Initialize();

   g_title.Initialize("TITLE","NOAT","Registry");
   g_metric.Initialize("PNL","PNL",125.5,"USD");
   g_status.Initialize("ENTRY","Entry",NOAT_STATUS_PASS,"Allowed");
   g_progress.Initialize("RISK","Risk Load",0,100,65);

   if(!g_registry.Register(1,g_title)) return INIT_FAILED;
   if(!g_registry.Register(2,g_metric)) return INIT_FAILED;
   if(!g_registry.Register(3,g_status)) return INIT_FAILED;
   if(!g_registry.Register(4,g_progress)) return INIT_FAILED;

   g_registry.ApplyRect(1,20,20,340,50);
   g_registry.ApplyRect(2,20,78,160,64);
   g_registry.ApplyRect(3,188,78,172,64);
   g_registry.ApplyRect(4,20,150,340,64);

   PrintFormat(
      "M08-007-004 COMPONENT REGISTRY SANDBOX ONLINE count=%d revision=%I64u",
      g_registry.Count(),
      g_registry.Revision()
   );

   return INIT_SUCCEEDED;
}

void OnTick(){}
void OnDeinit(const int reason)
{
   g_title.Shutdown();
   g_metric.Shutdown();
   g_status.Shutdown();
   g_progress.Shutdown();
   g_registry.Shutdown();
}
