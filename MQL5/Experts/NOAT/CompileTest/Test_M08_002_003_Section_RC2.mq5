#property strict
#property version "1.00"
#include "../../../Include/NOAT/Presentation/Dashboard/NOAT_Section.mqh"

CNOAT_Section g_section;

int OnInit()
{
   if(!g_section.Initialize("MARKET")) return INIT_FAILED;
   if(!g_section.AddWidget("SYMBOL")) return INIT_FAILED;
   if(!g_section.AddWidget("SPREAD")) return INIT_FAILED;

   const ulong revision=g_section.Revision();

   if(!g_section.Activate()) return INIT_FAILED;
   if(g_section.Revision()!=revision) return INIT_FAILED;
   if(!g_section.Update()) return INIT_FAILED;

   return INIT_SUCCEEDED;
}

void OnDeinit(const int reason) { g_section.Shutdown(); }
void OnTick() {}
