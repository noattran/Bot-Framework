#property strict
#property version   "001.000"
#property description "NOAT M08-002-003 Section compile test"

#include "../../../Include/NOAT/Presentation/Dashboard/NOAT_Section.mqh"

CNOAT_Section g_section;

int OnInit()
{
   if(!g_section.Initialize("market"))
      return INIT_FAILED;

   if(!g_section.AddWidget("symbol"))
      return INIT_FAILED;

   if(!g_section.AddWidget("spread"))
      return INIT_FAILED;

   if(!g_section.Activate())
      return INIT_FAILED;

   if(!g_section.Update())
      return INIT_FAILED;

   PrintFormat("M08-002-003 COMPILE TEST PASS section=%s widgets=%d revision=%I64u",
               g_section.Name(),g_section.WidgetCount(),g_section.Revision());
   return INIT_SUCCEEDED;
}

void OnDeinit(const int reason)
{
   g_section.Shutdown();
}

void OnTick()
{
}
