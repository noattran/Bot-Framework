#property strict
#property version "1.02"

#include "../../../Include/NOAT/Presentation/M10RC2/NOAT_M10RC2_Runtime.mqh"

input int InpStressIterationsPerUpdate=25;

CNOAT_M10RC2_Runtime g_runtime;

int OnInit()
  {
   if(!EventSetMillisecondTimer(250)) return INIT_FAILED;
   g_runtime.Initialize(12,24,720,520,11,InpStressIterationsPerUpdate);
   g_runtime.SetPage(NOAT_M10RC2_PAGE_DEBUG);
   g_runtime.Update();
   Print("NOAT M10 RC2 SANDBOX ONLINE");
   return INIT_SUCCEEDED;
  }

void OnDeinit(const int reason)
  {
   EventKillTimer();
   g_runtime.Shutdown();
  }

void OnTick() { g_runtime.Update(); }
void OnTimer() { g_runtime.Update(); }

void OnChartEvent(const int id,const long &lparam,
                  const double &dparam,const string &sparam)
  {
   g_runtime.HandleChartEvent(id,lparam,dparam,sparam);
  }
