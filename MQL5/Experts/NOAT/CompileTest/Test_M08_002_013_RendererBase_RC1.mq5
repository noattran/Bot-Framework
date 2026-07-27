#property strict
#property version "1.00"

#include "../../../Include/NOAT/Presentation/Dashboard/Renderer/NOAT_RendererBase.mqh"
CNOAT_RendererBase g_renderer;
CNOAT_WidgetBase g_widget;
int OnInit()
{
   if(!g_renderer.Initialize(ChartID(),"NOAT_TEST")) return INIT_FAILED;
   if(!g_widget.Initialize("W",NOAT_WIDGET_TYPE_CUSTOM)) return INIT_FAILED;
   if(!g_renderer.RenderWidget(g_widget)) return INIT_FAILED;
   return INIT_SUCCEEDED;
}
void OnDeinit(const int reason){ g_widget.Shutdown(); g_renderer.Shutdown(); }
void OnTick(){}
