#property strict
#property version "1.00"

#include "../../../Include/NOAT/Presentation/Dashboard/Renderer/NOAT_LabelRenderer.mqh"

CNOAT_ObjectManager g_manager;
CNOAT_LabelRenderer g_renderer;
CNOAT_LabelWidget g_label;

int OnInit()
{
   if(!g_manager.Initialize(ChartID(),"NOAT_LABEL_RC2"))
      return INIT_FAILED;

   if(!g_renderer.Initialize(g_manager))
      return INIT_FAILED;

   if(!g_label.Initialize(
         "TITLE",
         "NOAT Framework long title requiring ellipsis"))
      return INIT_FAILED;

   g_label.SetRect(20,20,220,28);
   g_label.SetFontSize(13);
   g_label.SetBold(true);
   g_label.SetTextAlignment(NOAT_LABEL_TEXT_ALIGN_CENTER);
   g_label.SetColorToken("TEXT_ACCENT");

   g_manager.BeginBatch();

   if(!g_renderer.Render(g_label))
      return INIT_FAILED;

   g_manager.EndBatch();
   return INIT_SUCCEEDED;
}

void OnTick(){}

void OnDeinit(const int reason)
{
   g_label.Shutdown();
   g_renderer.Shutdown();
   g_manager.Shutdown();
}
