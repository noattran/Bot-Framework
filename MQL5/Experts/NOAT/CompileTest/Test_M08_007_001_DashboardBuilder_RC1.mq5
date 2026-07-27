#property strict
#property version "1.00"

#include "../../../Include/NOAT/Presentation/Dashboard/DSL/NOAT_DashboardBuilder.mqh"

CNOAT_DashboardBuilder g_builder;

int OnInit()
{
   if(!g_builder.Initialize("NOAT_MAIN")) return INIT_FAILED;
   if(!g_builder.Page("OVERVIEW")) return INIT_FAILED;
   if(!g_builder.Section("MARKET")) return INIT_FAILED;
   if(!g_builder.MetricCard("SPREAD","Spread",15.2,"pts")) return INIT_FAILED;
   if(!g_builder.StatusCard("ENTRY","Entry",1,"Allowed")) return INIT_FAILED;

   if(g_builder.PageCount()!=1) return INIT_FAILED;
   if(g_builder.SectionCount()!=1) return INIT_FAILED;
   if(g_builder.ComponentCount()!=2) return INIT_FAILED;

   return INIT_SUCCEEDED;
}

void OnTick(){}
void OnDeinit(const int reason){ g_builder.Shutdown(); }
