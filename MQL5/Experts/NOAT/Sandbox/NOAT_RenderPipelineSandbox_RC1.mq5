#property strict
#property version "1.00"
#include "../../../Include/NOAT/Presentation/Dashboard/Integration/NOAT_RenderPipeline.mqh"
CNOAT_RendererBase r;CNOAT_RenderPipeline p;CNOAT_WidgetBase w[5];
int OnInit(){if(!r.Initialize(ChartID(),"NOAT_PIPE"))return INIT_FAILED;if(!p.Initialize(r))return INIT_FAILED;for(int i=0;i<5;i++){if(!w[i].Initialize(StringFormat("W%d",i),NOAT_WIDGET_TYPE_CUSTOM))return INIT_FAILED;if(!p.AddWidget(100+i,w[i]))return INIT_FAILED;}if(!p.Execute())return INIT_FAILED;PrintFormat("M08-003-002 PIPELINE PASS rendered=%d skipped=%d failed=%d",p.RenderedCount(),p.SkippedCount(),p.FailedCount());Print("M08-003-002 RENDER PIPELINE SANDBOX ONLINE");return INIT_SUCCEEDED;}
void OnTick(){}void OnDeinit(const int x){for(int i=0;i<5;i++)w[i].Shutdown();p.Shutdown();r.Shutdown();}
