#property strict
#property version "8.002"
#property description "NOAT M08-002 Widget Framework compile test"

#include "../../../Include/NOAT/Presentation/Dashboard/Widgets/NOAT_WidgetPanel.mqh"

CNOAT_WidgetPanel g_panel;

int OnInit()
  {
   string error="";
   if(!g_panel.Initialize(ChartID(),"M08_WIDGET_COMPILE","NOAT M08-002 WIDGETS",error))
     {
      Print("M08-002 init failed: ",error);
      return INIT_FAILED;
     }
   if(!g_panel.AddSection("section_market","MARKET",error)) return INIT_FAILED;
   if(!g_panel.AddValue("symbol","Symbol",_Symbol,error)) return INIT_FAILED;
   if(!g_panel.AddStatus("status","Framework","ONLINE",error,clrLime)) return INIT_FAILED;
   if(!g_panel.AddSeparator("separator_1",error)) return INIT_FAILED;
   if(!g_panel.AddLabel("note","Compile test only",error,C'150,165,180')) return INIT_FAILED;
   if(!g_panel.Render(true)) return INIT_FAILED;
   return INIT_SUCCEEDED;
  }

void OnDeinit(const int reason)
  {
   g_panel.Shutdown();
  }
