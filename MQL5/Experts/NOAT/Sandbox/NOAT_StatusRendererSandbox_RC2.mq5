#property strict
#property version "1.00"

#include "../../../Include/NOAT/Presentation/Dashboard/Renderer/NOAT_StatusRenderer.mqh"

CNOAT_ObjectManager g_manager;
CNOAT_StatusRenderer g_renderer;
CNOAT_StatusWidget g_statuses[4];
int g_step=0;

int OnInit()
{
   if(!g_manager.Initialize(ChartID(),"NOAT_STATUS_RC2"))
      return INIT_FAILED;

   if(!g_renderer.Initialize(g_manager))
      return INIT_FAILED;

   string ids[4]={"ENTRY","RISK","CONNECTION","DECISION"};

   g_manager.BeginBatch();

   for(int i=0;i<4;i++)
   {
      if(!g_statuses[i].Initialize(
            ids[i],
            "Initial decision reason"))
         return INIT_FAILED;

      g_statuses[i].SetRect(20,20+i*34,340,30);
      g_statuses[i].SetStatus(
         (ENUM_NOAT_STATUS_CODE)(1+i)
      );

      if(!g_renderer.Render(g_statuses[i]))
         return INIT_FAILED;
   }

   g_manager.EndBatch();

   EventSetTimer(1);
   Print("M08-004-004 RC2 STATUS RENDERER SANDBOX ONLINE");
   return INIT_SUCCEEDED;
}

void OnTimer()
{
   const int index=g_step%4;

   g_statuses[index].SetStatus(
      (ENUM_NOAT_STATUS_CODE)(1+(g_step%6))
   );

   g_statuses[index].SetMessage(
      StringFormat("Reason #%d",g_step)
   );

   g_manager.BeginBatch();
   g_renderer.Render(g_statuses[index]);
   g_manager.EndBatch();

   PrintFormat(
      "M08-004-004 RC2 Status rendered: %s status=%s create=%I64u set=%I64u skip=%I64u redraw=%I64u",
      g_statuses[index].Id(),
      g_statuses[index].StatusText(),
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

   for(int i=0;i<4;i++)
      g_statuses[i].Shutdown();

   g_renderer.Shutdown();
   g_manager.Shutdown();
}
