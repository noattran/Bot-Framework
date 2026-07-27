#property strict
#property version "1.00"
#include "../../../Include/NOAT/Presentation/Dashboard/Renderer/NOAT_ProgressRenderer.mqh"
CNOAT_ObjectManager m;CNOAT_ProgressRenderer r;CNOAT_ProgressWidget w;
int OnInit(){if(!m.Initialize(ChartID(),"NOAT_PROGRESS_TEST")||!r.Initialize(m)||!w.Initialize("RISK_LOAD"))return INIT_FAILED;w.SetRect(20,20,300,24);w.SetRange(0,100);w.SetValue(65);if(!r.Render(w))return INIT_FAILED;m.Redraw();return INIT_SUCCEEDED;}
void OnTick(){}void OnDeinit(const int reason){w.Shutdown();r.Shutdown();m.Shutdown();}
