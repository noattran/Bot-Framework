#property strict
#property version "1.00"

#include "../../../Include/NOAT/Presentation/Dashboard/Renderer/NOAT_ObjectManager.mqh"

CNOAT_ObjectManager g_manager;
int g_step=0;

int OnInit()
{
   if(!g_manager.Initialize(ChartID(),"NOAT_OBJ_RC2"))
      return INIT_FAILED;

   g_manager.BeginBatch();

   g_manager.SetRectangle(
      g_manager.BuildName("PANEL","BG"),
      20,20,340,110,
      C'25,30,38',
      C'75,85,100'
   );

   g_manager.SetLabel(
      g_manager.BuildName("TITLE","TEXT"),
      35,38,
      "NOAT ObjectManager RC2",
      "Arial",
      14,
      clrWhite
   );

   g_manager.EndBatch();

   EventSetTimer(1);
   Print("M08-004-001 RC2 OBJECT MANAGER SANDBOX ONLINE");
   return INIT_SUCCEEDED;
}

void OnTimer()
{
   const string text=StringFormat("Batch update #%d",g_step);
   const color c=(g_step%2==0 ? clrLime : clrGold);

   g_manager.BeginBatch();

   g_manager.SetLabel(
      g_manager.BuildName("VALUE","TEXT"),
      35,78,
      text,
      "Arial",
      12,
      c
   );

   // Unchanged duplicate call must be skipped.
   g_manager.SetLabel(
      g_manager.BuildName("VALUE","TEXT"),
      35,78,
      text,
      "Arial",
      12,
      c
   );

   g_manager.EndBatch();

   PrintFormat(
      "M08-004-001 RC2 Object updated: create=%I64u set=%I64u skip=%I64u redraw=%I64u batch=%I64u",
      g_manager.CreateCalls(),
      g_manager.SetCalls(),
      g_manager.SkipCalls(),
      g_manager.RedrawCalls(),
      g_manager.BatchCount()
   );

   g_step++;
}

void OnTick(){}

void OnDeinit(const int reason)
{
   EventKillTimer();
   g_manager.Shutdown();
}
