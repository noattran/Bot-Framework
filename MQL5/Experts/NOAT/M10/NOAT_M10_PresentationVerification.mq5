#property strict
#property version   "1.00"
#property description "NOAT M10 Presentation Verification Host"

#include "../../../Include/NOAT/Presentation/M10/NOAT_M10_Runtime.mqh"

input group "=== DASHBOARD ==="
input int InpDashboardX=12;
input int InpDashboardY=24;
input int InpDashboardWidth=620;
input int InpDashboardHeight=420;
input int InpFontSize=11;

input group "=== RUNTIME ==="
input int InpTimerMilliseconds=250;
input int InpStressIterationsPerUpdate=0;

CNOAT_M10_Runtime g_runtime;

int OnInit()
  {
   int timer_ms=MathMax(100,InpTimerMilliseconds);
   if(!EventSetMillisecondTimer(timer_ms))
     {
      Print("NOAT M10: EventSetMillisecondTimer failed. Error=",GetLastError());
      return INIT_FAILED;
     }

   if(!g_runtime.Initialize(InpDashboardX,
                            InpDashboardY,
                            InpDashboardWidth,
                            InpDashboardHeight,
                            InpFontSize,
                            InpStressIterationsPerUpdate))
     {
      EventKillTimer();
      return INIT_FAILED;
     }

   g_runtime.Update();
   return INIT_SUCCEEDED;
  }

void OnDeinit(const int reason)
  {
   EventKillTimer();
   g_runtime.Shutdown();
  }

void OnTick()
  {
   g_runtime.Update();
  }

void OnTimer()
  {
   g_runtime.Update();
  }

void OnChartEvent(const int id,
                  const long &lparam,
                  const double &dparam,
                  const string &sparam)
  {
   g_runtime.HandleChartEvent(id,lparam,dparam,sparam);
  }
