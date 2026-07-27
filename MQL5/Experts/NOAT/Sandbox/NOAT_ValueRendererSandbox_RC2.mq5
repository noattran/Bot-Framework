#property strict
#property version "1.00"

#include "../../../Include/NOAT/Presentation/Dashboard/Renderer/NOAT_ValueRenderer.mqh"

CNOAT_ObjectManager g_manager;
CNOAT_ValueRenderer g_renderer;
CNOAT_ValueWidget g_values[4];
int g_step=0;

int OnInit()
{
   if(!g_manager.Initialize(ChartID(),"NOAT_VALUE_RC2"))
      return INIT_FAILED;

   if(!g_renderer.Initialize(g_manager))
      return INIT_FAILED;

   string ids[4]={"SPREAD","PNL","DRAW_DOWN","LATENCY"};
   string labels[4]={"Spread","PNL","Drawdown","Latency"};
   string units[4]={"pts","USD","%","ms"};

   g_manager.BeginBatch();

   for(int i=0;i<4;i++)
   {
      if(!g_values[i].Initialize(ids[i],labels[i]))
         return INIT_FAILED;

      g_values[i].SetRect(20,20+i*30,330,26);
      g_values[i].SetDecimals(i==0 ? 1 : 2);
      g_values[i].SetUnit(units[i]);
      g_values[i].SetValue((i+1)*10.0);
      g_values[i].SetColorToken("TEXT_SUCCESS");

      if(!g_renderer.Render(g_values[i]))
         return INIT_FAILED;
   }

   g_manager.EndBatch();

   EventSetTimer(1);
   Print("M08-004-003 RC2 VALUE RENDERER SANDBOX ONLINE");
   return INIT_SUCCEEDED;
}

void OnTimer()
{
   const int index=g_step%4;
   const double value=((double)(g_step-6))*3.25;

   g_values[index].SetValue(value);
   g_values[index].SetColorToken(
      value<0.0 ? "TEXT_DANGER" : "TEXT_SUCCESS"
   );

   g_manager.BeginBatch();
   g_renderer.Render(g_values[index]);
   g_manager.EndBatch();

   PrintFormat(
      "M08-004-003 RC2 Value rendered: %s display=%s create=%I64u set=%I64u skip=%I64u redraw=%I64u",
      g_values[index].Id(),
      g_values[index].DisplayText(),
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
      g_values[i].Shutdown();

   g_renderer.Shutdown();
   g_manager.Shutdown();
}
