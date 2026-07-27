#property strict
#property version "1.00"

#include "../../../Include/NOAT/Presentation/Dashboard/Renderer/NOAT_ProgressRenderer.mqh"

CNOAT_ObjectManager g_manager;
CNOAT_ProgressRenderer g_renderer;
CNOAT_ProgressWidget g_progress;

int OnInit()
{
   if(!g_manager.Initialize(ChartID(),"NOAT_PROGRESS_RC2"))
      return INIT_FAILED;

   if(!g_renderer.Initialize(g_manager))
      return INIT_FAILED;

   if(!g_progress.Initialize("RISK_LOAD"))
      return INIT_FAILED;

   g_progress.SetRect(20,20,300,28);
   g_progress.SetRange(0,100);
   g_progress.SetValue(65);

   g_manager.BeginBatch();

   if(!g_renderer.Render(g_progress))
      return INIT_FAILED;

   g_manager.EndBatch();
   return INIT_SUCCEEDED;
}

void OnTick(){}

void OnDeinit(const int reason)
{
   g_progress.Shutdown();
   g_renderer.Shutdown();
   g_manager.Shutdown();
}
