#property strict
#property version   "0.801"
#property description "NOAT M08-002-001 Dashboard Root runtime sandbox"

#include "../../../Include/NOAT/Presentation/Dashboard/NOAT_Dashboard.mqh"

CNOAT_Dashboard g_dashboard;
int              g_step=0;

bool Check(const bool condition,const string message)
{
   if(condition)
      return true;

   Print("M08-002-001 FAIL: ",message," | error=",g_dashboard.LastError());
   return false;
}

int OnInit()
{
   if(!Check(g_dashboard.Initialize(),"Initialize"))
      return INIT_FAILED;

   Print("M08-002-001 Dashboard initialized");

   if(!Check(g_dashboard.AddPage("OVERVIEW"),"Add OVERVIEW"))
      return INIT_FAILED;
   Print("M08-002-001 Page added: OVERVIEW");

   if(!Check(g_dashboard.AddPage("RISK"),"Add RISK"))
      return INIT_FAILED;
   Print("M08-002-001 Page added: RISK");

   if(!Check(g_dashboard.AddPage("PNL-LOST"),"Add PNL-LOST"))
      return INIT_FAILED;
   Print("M08-002-001 Page added: PNL-LOST");

   if(!Check(g_dashboard.AddPage("DEBUG"),"Add DEBUG"))
      return INIT_FAILED;
   Print("M08-002-001 Page added: DEBUG");

   if(!Check(g_dashboard.Update(),"Initial update"))
      return INIT_FAILED;

   EventSetTimer(2);
   PrintFormat("M08-002-001 DASHBOARD ROOT ONLINE pages=%d active=%s revision=%I64u",
               g_dashboard.PageCount(),g_dashboard.ActivePage(),g_dashboard.Revision());
   return INIT_SUCCEEDED;
}

void OnTimer()
{
   string target="OVERVIEW";

   if(g_step%4==0) target="RISK";
   if(g_step%4==1) target="PNL-LOST";
   if(g_step%4==2) target="DEBUG";
   if(g_step%4==3) target="OVERVIEW";

   if(Check(g_dashboard.SetActivePage(target),"SetActivePage "+target))
   {
      Check(g_dashboard.Update(),"Update after page switch");
      PrintFormat("M08-002-001 Page switched: %s | dirty=%s | revision=%I64u",
                  g_dashboard.ActivePage(),
                  g_dashboard.IsDirty() ? "true" : "false",
                  g_dashboard.Revision());
   }

   g_step++;
}

void OnDeinit(const int reason)
{
   EventKillTimer();
   PrintFormat("M08-002-001 Dashboard shutdown pages=%d active=%s reason=%d",
               g_dashboard.PageCount(),g_dashboard.ActivePage(),reason);
   g_dashboard.Shutdown();
}

void OnTick()
{
   g_dashboard.Update();
}
