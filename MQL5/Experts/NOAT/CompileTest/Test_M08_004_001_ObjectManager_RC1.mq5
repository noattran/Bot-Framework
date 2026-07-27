#property strict
#property version "1.00"
#include "../../../Include/NOAT/Presentation/Dashboard/Renderer/NOAT_ObjectManager.mqh"
CNOAT_ObjectManager g;
int OnInit()
{
   if(!g.Initialize(ChartID(),"NOAT_OBJ_TEST")) return INIT_FAILED;
   if(!g.SetRectangle(g.BuildName("PANEL","BG"),20,20,260,70,clrBlack,clrGray)) return INIT_FAILED;
   if(!g.SetLabel(g.BuildName("TITLE","TEXT"),30,35,"NOAT Object Manager","Arial",12,clrWhite)) return INIT_FAILED;
   g.Redraw();
   return INIT_SUCCEEDED;
}
void OnTick(){}
void OnDeinit(const int reason){ g.Shutdown(); }
