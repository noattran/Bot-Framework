#property strict
#property version "1.00"
#include "../../../Include/NOAT/Presentation/Dashboard/Renderer/NOAT_LabelRenderer.mqh"
CNOAT_ObjectManager m;CNOAT_LabelRenderer r;CNOAT_LabelWidget w;
int OnInit(){if(!m.Initialize(ChartID(),"NOAT_LABEL_TEST"))return INIT_FAILED;if(!r.Initialize(m))return INIT_FAILED;if(!w.Initialize("TITLE","NOAT Framework"))return INIT_FAILED;w.SetRect(20,20,300,30);w.SetFontSize(14);w.SetBold(true);w.SetTextAlignment(NOAT_LABEL_TEXT_ALIGN_CENTER);w.SetColorToken("TEXT_ACCENT");if(!r.Render(w))return INIT_FAILED;m.Redraw();return INIT_SUCCEEDED;}
void OnTick(){}void OnDeinit(const int reason){w.Shutdown();r.Shutdown();m.Shutdown();}
