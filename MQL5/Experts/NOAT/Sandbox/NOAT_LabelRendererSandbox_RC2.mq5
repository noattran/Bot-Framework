#property strict
#property version "1.00"

#include "../../../Include/NOAT/Presentation/Dashboard/Renderer/NOAT_LabelRenderer.mqh"

CNOAT_ObjectManager g_manager;
CNOAT_LabelRenderer g_renderer;
CNOAT_LabelWidget g_labels[3];
int g_step=0;

int OnInit()
{
   if(!g_manager.Initialize(ChartID(),"NOAT_LABEL_RC2"))
      return INIT_FAILED;

   if(!g_renderer.Initialize(g_manager))
      return INIT_FAILED;

   string texts[3]=
   {
      "NOAT DASHBOARD WITH A VERY LONG TITLE",
      "MARKET STATUS",
      "DEBUG DECISION REASON"
   };

   g_manager.BeginBatch();

   for(int i=0;i<3;i++)
   {
      if(!g_labels[i].Initialize(StringFormat("L%d",i),texts[i]))
         return INIT_FAILED;

      g_labels[i].SetRect(20,20+i*34,250,26);
      g_labels[i].SetFontSize(11+i);
      g_labels[i].SetColorToken(
         i==0 ? "TEXT_ACCENT" :
         i==1 ? "TEXT_PRIMARY" :
                "TEXT_WARNING"
      );

      if(i==0)
      {
         g_labels[i].SetBold(true);
         g_labels[i].SetTextAlignment(
            NOAT_LABEL_TEXT_ALIGN_CENTER
         );
      }

      if(!g_renderer.Render(g_labels[i]))
         return INIT_FAILED;
   }

   g_manager.EndBatch();

   EventSetTimer(1);
   Print("M08-004-002 RC2 LABEL RENDERER SANDBOX ONLINE");
   return INIT_SUCCEEDED;
}

void OnTimer()
{
   const int index=g_step%3;

   g_labels[index].SetText(
      StringFormat(
         "LABEL %d LONG RUNTIME VALUE #%d",
         index,
         g_step
      )
   );

   g_labels[index].SetColorToken(
      g_step%2==0 ? "TEXT_SUCCESS" : "TEXT_WARNING"
   );

   g_manager.BeginBatch();
   g_renderer.Render(g_labels[index]);
   g_manager.EndBatch();

   PrintFormat(
      "M08-004-002 RC2 Label rendered: %s create=%I64u set=%I64u skip=%I64u redraw=%I64u",
      g_labels[index].Id(),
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
      g_labels[i].Shutdown();

   g_renderer.Shutdown();
   g_manager.Shutdown();
}
