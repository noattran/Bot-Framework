#property strict
#property version "1.00"

#include "../../../Include/NOAT/Presentation/Dashboard/Renderer/NOAT_ValueRenderer.mqh"

CNOAT_ObjectManager g_manager;
CNOAT_ValueRenderer g_renderer;
CNOAT_ValueWidget g_value;

int OnInit()
{
   if(!g_manager.Initialize(ChartID(),"NOAT_VALUE_RC2"))
      return INIT_FAILED;

   if(!g_renderer.Initialize(g_manager))
      return INIT_FAILED;

   if(!g_value.Initialize("PNL","PNL"))
      return INIT_FAILED;

   g_value.SetRect(20,20,300,26);
   g_value.SetDecimals(2);
   g_value.SetUnit("USD");
   g_value.SetValue(12.5);
   g_value.SetColorToken("TEXT_SUCCESS");

   g_manager.BeginBatch();

   if(!g_renderer.Render(g_value))
      return INIT_FAILED;

   g_manager.EndBatch();
   return INIT_SUCCEEDED;
}

void OnTick(){}

void OnDeinit(const int reason)
{
   g_value.Shutdown();
   g_renderer.Shutdown();
   g_manager.Shutdown();
}
