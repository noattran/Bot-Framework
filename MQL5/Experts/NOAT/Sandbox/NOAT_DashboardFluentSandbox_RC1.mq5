#property strict
#property version "1.00"

#include "../../../Include/NOAT/Presentation/Dashboard/DSL/NOAT_DashboardFluent.mqh"

CNOAT_DashboardFluent g_dashboard;

int OnInit()
{
   if(!g_dashboard.Initialize("NOAT_FLUENT"))
      return INIT_FAILED;

   g_dashboard
      .Page("OVERVIEW")
      .Section("MARKET")
      .TitleCard("TITLE","NOAT Framework","Dashboard DSL")
      .MetricCard("SPREAD","Spread",15.2,"pts")
      .StatusCard("ENTRY","Entry",1,"Allowed")
      .Section("RISK")
      .ProgressCard("RISK_LOAD","Risk Load",0,100,65)
      .WarningBanner("WARNING","Risk governor active")
      .Page("DEBUG")
      .Section("DECISION")
      .StatusCard("DECISION","Decision",2,"Waiting confirmation");

   if(!g_dashboard.Ok())
   {
      Print("M08-007-002 FAIL: ",g_dashboard.LastError());
      return INIT_FAILED;
   }

   CNOAT_DashboardBuilder *builder=g_dashboard.Builder();

   PrintFormat(
      "M08-007-002 FLUENT API SANDBOX ONLINE pages=%d sections=%d components=%d revision=%I64u",
      builder.PageCount(),
      builder.SectionCount(),
      builder.ComponentCount(),
      builder.Revision()
   );

   return INIT_SUCCEEDED;
}

void OnTick(){}
void OnDeinit(const int reason){ g_dashboard.Shutdown(); }
