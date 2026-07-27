#property strict
#property version "1.00"

#include "../../../Include/NOAT/Presentation/Dashboard/DSL/NOAT_DashboardBuilder.mqh"

CNOAT_DashboardBuilder g_builder;
int g_step=0;

int OnInit()
{
   if(!g_builder.Initialize("NOAT_MAIN")) return INIT_FAILED;

   g_builder.Page("OVERVIEW");
   g_builder.Section("MARKET");
   g_builder.MetricCard("SPREAD","Spread",15.2,"pts");
   g_builder.StatusCard("TREND","Trend",1,"PASS");

   g_builder.Section("RISK");
   g_builder.ProgressCard("RISK_LOAD","Risk Load",0,100,35);
   g_builder.WarningBanner("WARNING","Risk governor active");

   g_builder.Page("DEBUG");
   g_builder.Section("DECISION");
   g_builder.StatusCard("DECISION","Decision",2,"Waiting confirmation");

   EventSetTimer(2);

   PrintFormat(
      "M08-007-001 DASHBOARD BUILDER SANDBOX ONLINE pages=%d sections=%d components=%d revision=%I64u",
      g_builder.PageCount(),
      g_builder.SectionCount(),
      g_builder.ComponentCount(),
      g_builder.Revision()
   );

   return INIT_SUCCEEDED;
}

void OnTimer()
{
   g_builder.SetComponentValue("SPREAD",(double)((g_step*7)%30));
   g_builder.SetComponentValue("RISK_LOAD",(double)((g_step*13)%101));
   g_builder.SetComponentStatus("DECISION",1+(g_step%3),StringFormat("Reason #%d",g_step));

   PrintFormat(
      "M08-007-001 Builder updated revision=%I64u step=%d",
      g_builder.Revision(),
      g_step
   );

   g_step++;
}

void OnTick(){}
void OnDeinit(const int reason){ EventKillTimer(); g_builder.Shutdown(); }
