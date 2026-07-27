#property strict
#property version "1.00"
#include "../../../Include/NOAT/Presentation/Dashboard/Integration/NOAT_RenderPipeline.mqh"
#define ITERATIONS 500
CNOAT_RendererBase r;CNOAT_RenderPipeline p;CNOAT_WidgetBase *widgets[];

void ClearWidgets(){for(int i=0;i<ArraySize(widgets);i++){if(widgets[i]!=NULL){widgets[i].Shutdown();delete widgets[i];widgets[i]=NULL;}}ArrayResize(widgets,0);}
bool RunCase(int count){p.Shutdown();if(!p.Initialize(r))return false;ClearWidgets();ArrayResize(widgets,count);for(int i=0;i<count;i++){widgets[i]=new CNOAT_WidgetBase();if(widgets[i]==NULL||!widgets[i].Initialize(StringFormat("W%d",i),NOAT_WIDGET_TYPE_CUSTOM)||!p.AddWidget(i,*widgets[i]))return false;}ulong start=GetMicrosecondCount();for(int k=0;k<ITERATIONS;k++){int i=k%count;widgets[i].MarkStateDirty();widgets[i].Update();if(!p.Execute())return false;}ulong elapsed=GetMicrosecondCount()-start;PrintFormat("M08-003-005 PERF PASS widgets=%d iterations=%d total_us=%I64u avg_us=%.2f",count,ITERATIONS,elapsed,(double)elapsed/ITERATIONS);return true;}
int OnInit(){if(!r.Initialize(ChartID(),"NOAT_PERF")||!p.Initialize(r))return INIT_FAILED;if(!RunCase(100)||!RunCase(200)||!RunCase(500)||!RunCase(1000))return INIT_FAILED;Print("M08-003-005 PERFORMANCE TEST COMPLETE");return INIT_SUCCEEDED;}
void OnTick(){}void OnDeinit(const int x){ClearWidgets();p.Shutdown();r.Shutdown();}
