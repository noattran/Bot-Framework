#property strict
#property version "1.00"
#include "../../../Include/NOAT/Presentation/Dashboard/Renderer/NOAT_ObjectManager.mqh"
CNOAT_ObjectManager g; int step=0;
int OnInit()
{
   if(!g.Initialize(ChartID(),"NOAT_OBJ")) return INIT_FAILED;
   g.SetRectangle(g.BuildName("PANEL","BG"),20,20,320,100,C'25,30,38',C'70,80,95');
   g.SetLabel(g.BuildName("TITLE","TEXT"),35,35,"NOAT Object Manager","Arial",14,clrWhite);
   g.Redraw();
   EventSetTimer(1);
   Print("M08-004-001 OBJECT MANAGER SANDBOX ONLINE");
   return INIT_SUCCEEDED;
}
void OnTimer()
{
   string text=StringFormat("Update #%d",step);
   color c=(step%2==0 ? clrLime : clrGold);
   g.SetLabel(g.BuildName("VALUE","TEXT"),35,70,text,"Arial",12,c);
   g.SetLabel(g.BuildName("VALUE","TEXT"),35,70,text,"Arial",12,c);
   g.Redraw();
   PrintFormat("M08-004-001 Object updated: create=%I64u set=%I64u skip=%I64u",g.CreateCalls(),g.SetCalls(),g.SkipCalls());
   step++;
}
void OnTick(){}
void OnDeinit(const int reason){ EventKillTimer(); g.Shutdown(); }
