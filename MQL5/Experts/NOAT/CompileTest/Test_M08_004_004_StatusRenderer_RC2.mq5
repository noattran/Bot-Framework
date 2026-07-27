#property strict
#property version "1.00"

#include "../../../Include/NOAT/Presentation/Dashboard/Renderer/NOAT_StatusRenderer.mqh"

CNOAT_ObjectManager g_manager;
CNOAT_StatusRenderer g_renderer;
CNOAT_StatusWidget g_status;

int OnInit()
{
   if(!g_manager.Initialize(ChartID(),"NOAT_STATUS_RC2"))
      return INIT_FAILED;

   if(!g_renderer.Initialize(g_manager))
      return INIT_FAILED;

   if(!g_status.Initialize("DECISION","Entry allowed"))
      return INIT_FAILED;

   g_status.SetRect(20,20,320,30);
   g_status.SetStatus(NOAT_STATUS_PASS);

   g_manager.BeginBatch();

   if(!g_renderer.Render(g_status))
      return INIT_FAILED;

   g_manager.EndBatch();
   return INIT_SUCCEEDED;
}

void OnTick(){}

void OnDeinit(const int reason)
{
   g_status.Shutdown();
   g_renderer.Shutdown();
   g_manager.Shutdown();
}
