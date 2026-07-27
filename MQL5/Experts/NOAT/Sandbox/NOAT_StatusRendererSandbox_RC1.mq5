#property strict
#property version "1.00"
#include "../../../Include/NOAT/Presentation/Dashboard/Renderer/NOAT_StatusRenderer.mqh"
CNOAT_ObjectManager m;CNOAT_StatusRenderer r;CNOAT_StatusWidget w[4];int step=0;
int OnInit(){if(!m.Initialize(ChartID(),"NOAT_STATUS")||!r.Initialize(m))return INIT_FAILED;string id[4]={"ENTRY","RISK","CONNECTION","DECISION"};for(int i=0;i<4;i++){if(!w[i].Initialize(id[i],"Initial state"))return INIT_FAILED;w[i].SetRect(20,20+i*36,320,28);w[i].SetStatus((ENUM_NOAT_STATUS_CODE)(1+i));if(!r.Render(w[i]))return INIT_FAILED;}m.Redraw();EventSetTimer(1);Print("M08-004-004 STATUS RENDERER SANDBOX ONLINE");return INIT_SUCCEEDED;}
void OnTimer(){int i=step%4;w[i].SetStatus((ENUM_NOAT_STATUS_CODE)(1+step%6));w[i].SetMessage(StringFormat("Update #%d",step));r.Render(w[i]);m.Redraw();PrintFormat("M08-004-004 Status rendered: %s status=%s create=%I64u set=%I64u skip=%I64u",w[i].Id(),w[i].StatusText(),m.CreateCalls(),m.SetCalls(),m.SkipCalls());step++;}
void OnTick(){}void OnDeinit(const int reason){EventKillTimer();for(int i=0;i<4;i++)w[i].Shutdown();r.Shutdown();m.Shutdown();}
