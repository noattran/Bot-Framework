#property strict
#property version "1.00"

#include "../../../Include/NOAT/Presentation/Dashboard/Renderer/NOAT_ObjectManager.mqh"

CNOAT_ObjectManager g_manager;

int OnInit()
{
   if(!g_manager.Initialize(ChartID(),"NOAT_OBJ_RC2"))
      return INIT_FAILED;

   g_manager.BeginBatch();

   if(!g_manager.SetRectangle(
         g_manager.BuildName("PANEL","BG"),
         20,20,300,90,
         C'25,30,38',
         C'75,85,100'))
      return INIT_FAILED;

   if(!g_manager.SetLabel(
         g_manager.BuildName("TITLE","TEXT"),
         35,38,
         "NOAT ObjectManager RC2",
         "Arial",
         13,
         clrWhite))
      return INIT_FAILED;

   if(!g_manager.EndBatch())
      return INIT_FAILED;

   return INIT_SUCCEEDED;
}

void OnTick(){}

void OnDeinit(const int reason)
{
   g_manager.Shutdown();
}
