#property strict
#property version "1.00"
#include "../../../Include/NOAT/Presentation/Dashboard/Integration/NOAT_RenderPipeline.mqh"
CNOAT_RendererBase r;CNOAT_RenderPipeline p;CNOAT_WidgetBase w;
int OnInit(){if(!r.Initialize(ChartID(),"NOAT"))return INIT_FAILED;if(!p.Initialize(r))return INIT_FAILED;if(!w.Initialize("W",NOAT_WIDGET_TYPE_CUSTOM))return INIT_FAILED;if(!p.AddWidget(1,w))return INIT_FAILED;if(!p.Execute())return INIT_FAILED;return INIT_SUCCEEDED;}
void OnTick(){}void OnDeinit(const int x){w.Shutdown();p.Shutdown();r.Shutdown();}
