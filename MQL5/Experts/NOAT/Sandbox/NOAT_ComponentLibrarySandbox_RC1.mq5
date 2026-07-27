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

int g_step=0;

int OnInit()
{
   if(!g_title.Initialize("TITLE","NOAT FRAMEWORK","Component Library RC1"))
      return INIT_FAILED;

   if(!g_metric.Initialize("PNL","PNL",125.50,"USD"))
      return INIT_FAILED;

   if(!g_status.Initialize("ENTRY","Entry Decision",NOAT_STATUS_PASS,"Entry allowed"))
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

   g_title.SetRect(20,20,340,50);
   g_header.SetRect(20,76,340,24);
   g_metric.SetRect(20,106,160,64);
   g_status.SetRect(190,106,170,64);
   g_progress.SetRect(20,178,340,64);
   g_row.SetRect(20,250,340,28);
   g_debug.SetRect(20,286,340,36);
   g_decision.SetRect(20,330,340,36);
   g_info.SetRect(20,374,340,28);
   g_warning.SetRect(20,410,340,28);

   EventSetTimer(2);

   PrintFormat(
      "M08-006 COMPONENT LIBRARY SANDBOX ONLINE title_rev=%I64u metric_rev=%I64u status_rev=%I64u progress_rev=%I64u",
      g_title.Revision(),
      g_metric.Revision(),
      g_status.Revision(),
      g_progress.Revision()
   );

   return INIT_SUCCEEDED;
}

void OnTimer()
{
   const double pnl=((double)(g_step-5))*25.0;
   const double risk=(double)((g_step*13)%101);

   g_metric.SetValue(pnl);
   g_metric.SetColorToken(
      pnl>=0.0 ? "TEXT_SUCCESS" : "TEXT_DANGER"
   );

   const ENUM_NOAT_STATUS_CODE status=
      (ENUM_NOAT_STATUS_CODE)(1+(g_step%3));

   g_status.SetStatus(
      status,
      status==NOAT_STATUS_PASS ? "Entry allowed" :
      status==NOAT_STATUS_WAIT ? "Waiting confirmation" :
                                "Blocked by risk"
   );

   g_progress.SetValue(risk);
   g_row.SetValue((double)((g_step*7)%30));

   PrintFormat(
      "M08-006 Components updated: pnl=%.2f risk=%.1f status=%d revisions=%I64u/%I64u/%I64u/%I64u",
      pnl,
      risk,
      (int)status,
      g_metric.Revision(),
      g_status.Revision(),
      g_progress.Revision(),
      g_row.Revision()
   );

   g_step++;
}

void OnTick(){}

void OnDeinit(const int reason)
{
   EventKillTimer();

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

   PrintFormat(
      "M08-006 COMPONENT LIBRARY SANDBOX OFFLINE reason=%d",
      reason
   );
}
