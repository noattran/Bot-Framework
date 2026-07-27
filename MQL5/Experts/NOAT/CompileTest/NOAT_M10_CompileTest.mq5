#property strict
#property version "1.00"

#include "../../../Include/NOAT/Presentation/M10/NOAT_M10_Runtime.mqh"

CNOAT_M10_Runtime g_runtime;

int OnInit()
  {
   Print("NOAT M10 COMPILE TEST PASS");
   return INIT_SUCCEEDED;
  }

void OnDeinit(const int reason) {}
void OnTick() {}
