#property strict
#property version "1.00"
#include "../../../Include/NOAT/Presentation/Dashboard/Renderer/NOAT_StatusRenderer.mqh"
CNOAT_ObjectManager m;CNOAT_StatusRenderer r;CNOAT_StatusWidget w;
int OnInit(){if(!m.Initialize(ChartID(),"NOAT_STATUS_TEST")||!r.Initialize(m)||!w.Initialize("DECISION","Entry allowed"))return INIT_FAILED;w.SetRect(20,20,300,28);w.SetStatus(NOAT_STATUS_PASS);if(!r.Render(w))return INIT_FAILED;m.Redraw();return INIT_SUCCEEDED;}
void OnTick(){}void OnDeinit(const int reason){w.Shutdown();r.Shutdown();m.Shutdown();}
