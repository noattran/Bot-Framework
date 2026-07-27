#property strict
#property version "1.00"

#include "../../../Include/NOAT/Presentation/Dashboard/DSL/NOAT_DashboardRuntimeRefresh.mqh"
#include "../../../Include/NOAT/Presentation/Dashboard/Components/NOAT_ComponentLibrary.mqh"

CNOAT_DashboardBuilder g_builder;
CNOAT_DashboardAutoLayout g_layout;
CNOAT_ComponentRegistry g_registry;
CNOAT_DashboardRuntimeRefresh g_runtime;

CNOAT_TitleCard g_title;
CNOAT_MetricCard g_pnl;
CNOAT_MetricCard g_spread;
CNOAT_StatusCard g_entry;
CNOAT_ProgressCard g_risk;

int g_page_uid=NOAT_DSL_UID_NONE;
int g_step=0;

bool RegisterComponents(void)
{
   SNOAT_DSLComponent descriptor;

   for(int i=0;i<g_builder.ComponentCount();i++)
   {
      if(!g_builder.GetComponentAt(i,descriptor))
         return false;

      if(descriptor.id=="TITLE")
      {
         g_title.Initialize("TITLE","NOAT Framework","Runtime Refresh");
         if(!g_registry.Register(descriptor.uid,g_title)) return false;
      }
      else if(descriptor.id=="PNL")
      {
         g_pnl.Initialize("PNL","PNL",descriptor.value,descriptor.unit);
         if(!g_registry.Register(descriptor.uid,g_pnl)) return false;
      }
      else if(descriptor.id=="SPREAD")
      {
         g_spread.Initialize("SPREAD","Spread",descriptor.value,descriptor.unit);
         if(!g_registry.Register(descriptor.uid,g_spread)) return false;
      }
      else if(descriptor.id=="ENTRY")
      {
         g_entry.Initialize("ENTRY","Entry",(ENUM_NOAT_STATUS_CODE)descriptor.status,descriptor.message);
         if(!g_registry.Register(descriptor.uid,g_entry)) return false;
      }
      else if(descriptor.id=="RISK")
      {
         g_risk.Initialize("RISK","Risk Load",descriptor.minimum,descriptor.maximum,descriptor.value);
         if(!g_registry.Register(descriptor.uid,g_risk)) return false;
      }
   }

   return true;
}

int OnInit()
{
   g_builder.Initialize("RUNTIME");
   g_builder.Page("OVERVIEW");
   g_page_uid=g_builder.ActivePageUid();
   g_builder.Section("MAIN");
   g_builder.TitleCard("TITLE","NOAT Framework","Runtime Refresh");
   g_builder.MetricCard("PNL","PNL",125.5,"USD");
   g_builder.MetricCard("SPREAD","Spread",15.2,"pts");
   g_builder.StatusCard("ENTRY","Entry",NOAT_STATUS_PASS,"Allowed");
   g_builder.ProgressCard("RISK","Risk Load",0,100,65);

   g_layout.Initialize(20,20,420,360);
   g_layout.SetMode(NOAT_AUTO_LAYOUT_TWO_COLUMN);
   g_layout.SetPadding(8);
   g_layout.SetGap(8);

   g_registry.Initialize();

   if(!RegisterComponents())
      return INIT_FAILED;

   g_runtime.Initialize(g_builder,g_layout,g_registry);

   if(!g_runtime.Refresh(g_page_uid))
      return INIT_FAILED;

   EventSetTimer(2);

   PrintFormat(
      "M08-007-005 RUNTIME REFRESH SANDBOX ONLINE refresh=%I64u updates=%I64u skipped=%I64u",
      g_runtime.RefreshCount(),
      g_runtime.ComponentUpdates(),
      g_runtime.SkippedCount()
   );

   return INIT_SUCCEEDED;
}

void OnTimer()
{
   const double pnl=((double)(g_step-5))*25.0;
   const double spread=(double)((g_step*7)%30);
   const double risk=(double)((g_step*13)%101);

   g_builder.SetComponentValue("PNL",pnl);
   g_builder.SetComponentValue("SPREAD",spread);
   g_builder.SetComponentValue("RISK",risk);

   g_pnl.SetValue(pnl);
   g_spread.SetValue(spread);
   g_risk.SetValue(risk);

   g_runtime.Refresh(g_page_uid);

   // Immediate second refresh should be skipped.
   g_runtime.Refresh(g_page_uid);

   PrintFormat(
      "M08-007-005 Runtime updated: pnl=%.2f spread=%.1f risk=%.1f refresh=%I64u updates=%I64u skipped=%I64u",
      pnl,
      spread,
      risk,
      g_runtime.RefreshCount(),
      g_runtime.ComponentUpdates(),
      g_runtime.SkippedCount()
   );

   g_step++;
}

void OnTick(){}

void OnDeinit(const int reason)
{
   EventKillTimer();

   g_runtime.Shutdown();
   g_title.Shutdown();
   g_pnl.Shutdown();
   g_spread.Shutdown();
   g_entry.Shutdown();
   g_risk.Shutdown();
   g_registry.Shutdown();
   g_layout.Shutdown();
   g_builder.Shutdown();
}
