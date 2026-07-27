#property strict
#property version "1.00"
#include "../../../Include/NOAT/Presentation/Dashboard/Renderer/NOAT_LabelRenderer.mqh"
CNOAT_ObjectManager m;CNOAT_LabelRenderer r;CNOAT_LabelWidget w[3];int step=0;
int OnInit()
{
   if(!m.Initialize(ChartID(),"NOAT_LABEL")||!r.Initialize(m))return INIT_FAILED;
   string text[3]={"NOAT DASHBOARD","MARKET STATUS","DEBUG DECISION"};
   string token[3]={"TEXT_ACCENT","TEXT_PRIMARY","TEXT_WARNING"};
   for(int i=0;i<3;i++){if(!w[i].Initialize(StringFormat("L%d",i),text[i]))return INIT_FAILED;w[i].SetRect(20,20+i*35,320,28);w[i].SetFontSize(12+i);w[i].SetColorToken(token[i]);if(i==0)w[i].SetBold(true);if(!r.Render(w[i]))return INIT_FAILED;}
   m.Redraw();EventSetTimer(1);Print("M08-004-002 LABEL RENDERER SANDBOX ONLINE");return INIT_SUCCEEDED;
}
void OnTimer(){int i=step%3;w[i].SetText(StringFormat("%s #%d",w[i].Id(),step));w[i].SetColorToken(step%2==0?"TEXT_SUCCESS":"TEXT_WARNING");r.Render(w[i]);m.Redraw();PrintFormat("M08-004-002 Label rendered: %s create=%I64u set=%I64u skip=%I64u",w[i].Id(),m.CreateCalls(),m.SetCalls(),m.SkipCalls());step++;}
void OnTick(){}void OnDeinit(const int reason){EventKillTimer();for(int i=0;i<3;i++)w[i].Shutdown();r.Shutdown();m.Shutdown();}
