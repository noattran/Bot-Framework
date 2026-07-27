#property strict
#property version   "0.802"
#property description "NOAT M08-002-002 Page compile test"

#include "../../../Include/NOAT/Presentation/Dashboard/NOAT_Page.mqh"

CNOAT_Page g_page;

int OnInit()
{
   if(!g_page.Initialize("overview"))
      return INIT_FAILED;

   if(!g_page.AddSection("market"))
      return INIT_FAILED;

   if(!g_page.AddSection("risk / pnl"))
      return INIT_FAILED;

   if(!g_page.Activate())
      return INIT_FAILED;

   if(!g_page.Update())
      return INIT_FAILED;

   PrintFormat("M08-002-002 COMPILE TEST PASS page=%s sections=%d revision=%I64u",
               g_page.Name(),g_page.SectionCount(),g_page.Revision());
   return INIT_SUCCEEDED;
}

void OnDeinit(const int reason)
{
   g_page.Shutdown();
}

void OnTick()
{
}
