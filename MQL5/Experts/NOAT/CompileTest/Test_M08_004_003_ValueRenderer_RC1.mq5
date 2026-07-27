#property strict
#property version "1.00"
#include "../../../Include/NOAT/Presentation/Dashboard/Renderer/NOAT_ValueRenderer.mqh"
CNOAT_ObjectManager m;CNOAT_ValueRenderer r;CNOAT_ValueWidget w;
int OnInit(){if(!m.Initialize(ChartID(),"NOAT_VALUE_TEST")||!r.Initialize(m)||!w.Initialize("SPREAD","Spread"))return INIT_FAILED;w.SetRect(20,20,300,26);w.SetDecimals(1);w.SetUnit("pts");w.SetValue(12.5);if(!r.Render(w))return INIT_FAILED;m.Redraw();return INIT_SUCCEEDED;}
void OnTick(){}void OnDeinit(const int reason){w.Shutdown();r.Shutdown();m.Shutdown();}
