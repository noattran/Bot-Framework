#property strict
#property version "1.00"
#include "../../../Include/NOAT/Presentation/Dashboard/Renderer/NOAT_ProgressRenderer.mqh"
CNOAT_ObjectManager m;CNOAT_ProgressRenderer r;CNOAT_ProgressWidget w[3];int step=0;
int OnInit(){if(!m.Initialize(ChartID(),"NOAT_PROGRESS")||!r.Initialize(m))return INIT_FAILED;string id[3]={"RISK_LOAD","BASKET_TARGET","MARGIN_USAGE"};for(int i=0;i<3;i++){if(!w[i].Initialize(id[i]))return INIT_FAILED;w[i].SetRect(20,20+i*38,340,26);w[i].SetRange(0,100);w[i].SetValue((i+1)*25);if(!r.Render(w[i]))return INIT_FAILED;}m.Redraw();EventSetTimer(1);Print("M08-004-005 PROGRESS RENDERER SANDBOX ONLINE");return INIT_SUCCEEDED;}
void OnTimer(){int i=step%3;double v=(step*11)%101;w[i].SetValue(v);w[i].SetForegroundToken(v<60?"PROGRESS_FILL":v<85?"TEXT_WARNING":"TEXT_DANGER");r.Render(w[i]);m.Redraw();PrintFormat("M08-004-005 Progress rendered: %s value=%.1f text=%s create=%I64u set=%I64u skip=%I64u",w[i].Id(),w[i].Value(),w[i].DisplayText(),m.CreateCalls(),m.SetCalls(),m.SkipCalls());step++;}
void OnTick(){}void OnDeinit(const int reason){EventKillTimer();for(int i=0;i<3;i++)w[i].Shutdown();r.Shutdown();m.Shutdown();}
