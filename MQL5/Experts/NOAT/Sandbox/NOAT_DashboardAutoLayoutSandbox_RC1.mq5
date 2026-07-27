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
   g_builder.TitleCard("TITLE","NOAT Framework","AutoLayout");
   g_builder.MetricCard("PNL","PNL",125.5,"USD");
   g_builder.MetricCard("SPREAD","Spread",15.2,"pts");
   g_builder.StatusCard("ENTRY","Entry",1,"Allowed");
   g_builder.ProgressCard("RISK","Risk Load",0,100,65);
   g_builder.WarningBanner("WARN","Risk governor active");

   g_layout.Initialize(20,20,420,420);
   g_layout.SetMode(NOAT_AUTO_LAYOUT_TWO_COLUMN);
   g_layout.SetPadding(8);
   g_layout.SetGap(8);

   if(!g_layout.Compute(g_builder,page_uid))
      return INIT_FAILED;

   PrintFormat(
      "M08-007-003 AUTO LAYOUT SANDBOX ONLINE rects=%d revision=%I64u",
      g_layout.RectCount(),
      g_layout.Revision()
   );

   for(int i=0;i<g_layout.RectCount();i++)
   {
      SNOAT_AutoLayoutRect rect;
      g_layout.GetRectAt(i,rect);

      PrintFormat(
         "M08-007-003 Rect uid=%d x=%d y=%d w=%d h=%d",
         rect.component_uid,
         rect.x,
         rect.y,
         rect.width,
         rect.height
      );
   }

   return INIT_SUCCEEDED;
}

void OnTick(){}
void OnDeinit(const int reason){ g_layout.Shutdown(); g_builder.Shutdown(); }
