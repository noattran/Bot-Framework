#property strict
#property version "1.00"
#include "../../../Include/NOAT/Presentation/Dashboard/Renderer/NOAT_ValueRenderer.mqh"
CNOAT_ObjectManager m;CNOAT_ValueRenderer r;CNOAT_ValueWidget w[4];int step=0;
int OnInit(){if(!m.Initialize(ChartID(),"NOAT_VALUE")||!r.Initialize(m))return INIT_FAILED;string id[4]={"SPREAD","PNL","DRAW_DOWN","LATENCY"};string unit[4]={"pts","USD","%","ms"};for(int i=0;i<4;i++){if(!w[i].Initialize(id[i],id[i]))return INIT_FAILED;w[i].SetRect(20,20+i*30,320,26);w[i].SetDecimals(i==0?1:2);w[i].SetUnit(unit[i]);w[i].SetValue((i+1)*10);if(!r.Render(w[i]))return INIT_FAILED;}m.Redraw();EventSetTimer(1);Print("M08-004-003 VALUE RENDERER SANDBOX ONLINE");return INIT_SUCCEEDED;}
void OnTimer(){int i=step%4;double v=(step-6)*3.25;w[i].SetValue(v);w[i].SetColorToken(v<0?"TEXT_DANGER":"TEXT_SUCCESS");r.Render(w[i]);m.Redraw();PrintFormat("M08-004-003 Value rendered: %s display=%s create=%I64u set=%I64u skip=%I64u",w[i].Id(),w[i].DisplayText(),m.CreateCalls(),m.SetCalls(),m.SkipCalls());step++;}
void OnTick(){}void OnDeinit(const int reason){EventKillTimer();for(int i=0;i<4;i++)w[i].Shutdown();r.Shutdown();m.Shutdown();}
