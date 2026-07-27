#property strict
#property version "1.00"

#include "../../../Include/NOAT/Presentation/Dashboard/Components/NOAT_ComponentLibrary.mqh"

CNOAT_TitleCard g_title;
CNOAT_MetricCard g_metric;
CNOAT_StatusCard g_status;
CNOAT_ProgressCard g_progress;
CNOAT_SectionHeader g_header;
CNOAT_StatisticRow g_row;
CNOAT_DebugItem g_debug;
CNOAT_DecisionItem g_decision;
CNOAT_Banner g_info;
CNOAT_Banner g_warning;

int OnInit()
{
   if(!g_title.Initialize("TITLE","NOAT Framework","Component Library"))
      return INIT_FAILED;

   if(!g_metric.Initialize("PNL","PNL",125.50,"USD"))
      return INIT_FAILED;

   if(!g_status.Initialize("ENTRY","Entry",NOAT_STATUS_PASS,"Allowed"))
      return INIT_FAILED;

   if(!g_progress.Initialize("RISK","Risk Load",0,100,65))
      return INIT_FAILED;

   if(!g_header.Initialize("MARKET","MARKET"))
      return INIT_FAILED;

   if(!g_row.Initialize("SPREAD","Spread",15.2,"pts"))
      return INIT_FAILED;

   if(!g_debug.Initialize("RULE1","Spread Filter",NOAT_STATUS_PASS,"Within limit"))
      return INIT_FAILED;

   if(!g_decision.Initialize("D1","12:30",NOAT_STATUS_WAIT,"Waiting candle"))
      return INIT_FAILED;

   if(!g_info.InitializeInfo("INFO","Framework online"))
      return INIT_FAILED;

   if(!g_warning.InitializeWarning("WARN","High drawdown"))
      return INIT_FAILED;

   return INIT_SUCCEEDED;
}

void OnTick(){}

void OnDeinit(const int reason)
{
   g_title.Shutdown();
   g_metric.Shutdown();
   g_status.Shutdown();
   g_progress.Shutdown();
   g_header.Shutdown();
   g_row.Shutdown();
   g_debug.Shutdown();
   g_decision.Shutdown();
   g_info.Shutdown();
   g_warning.Shutdown();
}
