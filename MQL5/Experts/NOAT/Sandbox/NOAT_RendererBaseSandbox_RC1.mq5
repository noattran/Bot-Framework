#property strict
#property version "1.00"

#include "../../../Include/NOAT/Presentation/Dashboard/Renderer/NOAT_RendererBase.mqh"

CNOAT_RendererBase g_renderer;
CNOAT_WidgetBase g_widgets[3];

int OnInit()
{
   if(!g_renderer.Initialize(ChartID(),"NOAT_SANDBOX")) return INIT_FAILED;
   for(int i=0;i<3;i++)
   {
      if(!g_widgets[i].Initialize(StringFormat("W%d",i),NOAT_WIDGET_TYPE_CUSTOM)) return INIT_FAILED;
      if(!g_widgets[i].SetRect(10,10+i*30,200,24)) return INIT_FAILED;
      if(!g_renderer.RenderWidget(g_widgets[i])) return INIT_FAILED;
      PrintFormat("M08-002-013 Render contract: widget=%s object=%s result=%s",
                  g_widgets[i].Id(),g_renderer.BuildObjectName(g_widgets[i],"BODY"),
                  g_renderer.LastResultText());
   }
   g_widgets[1].SetVisible(false);
   if(!g_renderer.RenderWidget(g_widgets[1])) return INIT_FAILED;
   if(g_renderer.LastResult()!=NOAT_RENDERER_RESULT_SKIPPED) return INIT_FAILED;
   Print("M08-002-013 RENDERER CONTRACT PASS");
   Print("M08-002-013 RENDERER BASE SANDBOX ONLINE");
   return INIT_SUCCEEDED;
}
void OnTick(){}
void OnDeinit(const int reason){ for(int i=0;i<3;i++) g_widgets[i].Shutdown(); g_renderer.Shutdown(); }
