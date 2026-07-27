#property strict
#property version "1.00"

#include "../../../Include/NOAT/Presentation/Dashboard/DSL/NOAT_DashboardAutoLayout.mqh"

CNOAT_DashboardBuilder g_builder;
CNOAT_DashboardAutoLayout g_layout;

int OnInit()
{
   g_builder.Initialize("AUTO");
   g_builder.Page("OVERVIEW");
   const int page_uid=g_builder.ActivePageUid();
   g_builder.Section("MAIN");
   g_builder.MetricCard("A","A",1);
   g_builder.MetricCard("B","B",2);

   if(!g_layout.Initialize(20,20,400,300)) return INIT_FAILED;
   g_layout.SetMode(NOAT_AUTO_LAYOUT_TWO_COLUMN);

   if(!g_layout.Compute(g_builder,page_uid)) return INIT_FAILED;
   if(g_layout.RectCount()!=2) return INIT_FAILED;

   return INIT_SUCCEEDED;
}

void OnTick(){}
void OnDeinit(const int reason){ g_layout.Shutdown(); g_builder.Shutdown(); }
