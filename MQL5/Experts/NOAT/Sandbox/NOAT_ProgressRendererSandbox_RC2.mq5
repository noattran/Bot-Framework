#property strict
#property version "1.00"

#include "../../../Include/NOAT/Presentation/Dashboard/Renderer/NOAT_ProgressRenderer.mqh"

CNOAT_ObjectManager g_manager;
CNOAT_ProgressRenderer g_renderer;
CNOAT_ProgressWidget g_progress[3];
int g_step=0;

int OnInit()
{
   if(!g_manager.Initialize(ChartID(),"NOAT_PROGRESS_RC2"))
      return INIT_FAILED;

   if(!g_renderer.Initialize(g_manager))
      return INIT_FAILED;

   string ids[3]=
   {
      "RISK_LOAD",
      "BASKET_TARGET",
      "MARGIN_USAGE"
   };

   g_manager.BeginBatch();

   for(int i=0;i<3;i++)
   {
      if(!g_progress[i].Initialize(ids[i]))
         return INIT_FAILED;

      g_progress[i].SetRect(20,20+i*46,340,32);
      g_progress[i].SetRange(0,100);
      g_progress[i].SetValue((i+1)*25);

      if(!g_renderer.Render(g_progress[i]))
         return INIT_FAILED;
   }

   g_manager.EndBatch();

   EventSetTimer(1);
   Print("M08-004-005 RC2 PROGRESS RENDERER SANDBOX ONLINE");
   return INIT_SUCCEEDED;
}

void OnTimer()
{
   const int index=g_step%3;
   const double value=(double)((g_step*11)%101);

   g_progress[index].SetValue(value);

   g_manager.BeginBatch();
   g_renderer.Render(g_progress[index]);
   g_manager.EndBatch();

   PrintFormat(
      "M08-004-005 RC2 Progress rendered: %s value=%.1f text=%s create=%I64u set=%I64u skip=%I64u redraw=%I64u",
      g_progress[index].Id(),
      g_progress[index].Value(),
      g_progress[index].DisplayText(),
      g_manager.CreateCalls(),
      g_manager.SetCalls(),
      g_manager.SkipCalls(),
      g_manager.RedrawCalls()
   );

   g_step++;
}

void OnTick(){}

void OnDeinit(const int reason)
{
   EventKillTimer();

   for(int i=0;i<3;i++)
      g_progress[i].Shutdown();

   g_renderer.Shutdown();
   g_manager.Shutdown();
}
