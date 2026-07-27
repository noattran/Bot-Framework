#property strict
#property version "1.00"

#include "../../../Include/NOAT/Presentation/M10/NOAT_M10_Runtime.mqh"

input int InpStressIterationsPerUpdate=25;

CNOAT_M10_Runtime g_runtime;

int OnInit()
  {
   EventSetMillisecondTimer(250);
   g_runtime.Initialize(12,24,620,420,11,InpStressIterationsPerUpdate);
   g_runtime.SetPage(NOAT_M10_PAGE_DEBUG);
   g_runtime.Update();
   Print("NOAT M10 SANDBOX ONLINE");
   return INIT_SUCCEEDED;
  }

void OnDeinit(const int reason)
  {
   EventKillTimer();
   g_runtime.Shutdown();
  }

void OnTick() { g_runtime.Update(); }
void OnTimer() { g_runtime.Update(); }

void OnChartEvent(const int id,
                  const long &lparam,
                  const double &dparam,
                  const string &sparam)
  {
   g_runtime.HandleChartEvent(id,lparam,dparam,sparam);
  }
