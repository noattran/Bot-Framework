#property strict
#property version   "0.802"
#property description "NOAT M08-002-002 Page runtime sandbox"

#include "../../../Include/NOAT/Presentation/Dashboard/NOAT_Page.mqh"

CNOAT_Page g_pages[4];
int        g_active_index=0;
int        g_step=0;

bool Check(const bool condition,const string operation,const int page_index=-1)
{
   if(condition)
      return true;

   string error="";
   if(page_index>=0 && page_index<ArraySize(g_pages))
      error=g_pages[page_index].LastError();

   Print("M08-002-002 FAIL: ",operation," | error=",error);
   return false;
}

bool InitializePage(const int index,const string name)
{
   if(!Check(g_pages[index].Initialize(name),"Initialize "+name,index))
      return false;

   if(!Check(g_pages[index].AddSection("HEADER"),"Add HEADER",index))
      return false;

   if(!Check(g_pages[index].AddSection("CONTENT"),"Add CONTENT",index))
      return false;

   if(!Check(g_pages[index].AddSection("FOOTER"),"Add FOOTER",index))
      return false;

   if(!Check(g_pages[index].Update(),"Initial Update "+name,index))
      return false;

   PrintFormat("M08-002-002 Page ready: %s | sections=%d | dirty=%s | revision=%I64u",
               g_pages[index].Name(),
               g_pages[index].SectionCount(),
               g_pages[index].IsDirty() ? "true" : "false",
               g_pages[index].Revision());
   return true;
}

bool SwitchPage(const int next_index)
{
   if(next_index<0 || next_index>=ArraySize(g_pages))
      return false;

   if(next_index==g_active_index)
      return true;

   if(!Check(g_pages[g_active_index].Deactivate(),"Deactivate current",g_active_index))
      return false;

   if(!Check(g_pages[next_index].Activate(),"Activate next",next_index))
      return false;

   if(!Check(g_pages[g_active_index].Update(),"Update old page",g_active_index))
      return false;

   if(!Check(g_pages[next_index].Update(),"Update new page",next_index))
      return false;

   g_active_index=next_index;

   PrintFormat("M08-002-002 Page switched: %s | active=%s | dirty=%s | reason=%s | revision=%I64u",
               g_pages[g_active_index].Name(),
               g_pages[g_active_index].IsActive() ? "true" : "false",
               g_pages[g_active_index].IsDirty() ? "true" : "false",
               g_pages[g_active_index].LastChangeReasonText(),
               g_pages[g_active_index].Revision());
   return true;
}

int OnInit()
{
   if(!InitializePage(0,"OVERVIEW")) return INIT_FAILED;
   if(!InitializePage(1,"RISK"))     return INIT_FAILED;
   if(!InitializePage(2,"PNL-LOST")) return INIT_FAILED;
   if(!InitializePage(3,"DEBUG"))    return INIT_FAILED;

   if(!Check(g_pages[0].Activate(),"Activate OVERVIEW",0))
      return INIT_FAILED;
   if(!Check(g_pages[0].Update(),"Update OVERVIEW",0))
      return INIT_FAILED;

   // Contract checks: duplicate section must fail, disabling active page must fail.
   if(g_pages[0].AddSection("CONTENT"))
   {
      Print("M08-002-002 FAIL: duplicate section was accepted");
      return INIT_FAILED;
   }

   if(g_pages[0].SetEnabled(false))
   {
      Print("M08-002-002 FAIL: active page was disabled");
      return INIT_FAILED;
   }

   EventSetTimer(2);
   PrintFormat("M08-002-002 PAGE SANDBOX ONLINE pages=%d active=%s",
               ArraySize(g_pages),g_pages[g_active_index].Name());
   return INIT_SUCCEEDED;
}

void OnTimer()
{
   const int next_index=(g_active_index+1)%ArraySize(g_pages);
   SwitchPage(next_index);

   // Exercise section state without changing registry size.
   const bool enable_footer=(g_step%2==0);
   Check(g_pages[g_active_index].SetSectionEnabled("FOOTER",enable_footer),
         "Set FOOTER state",g_active_index);
   Check(g_pages[g_active_index].Update(),"Update section state",g_active_index);

   g_step++;
}

void OnTick()
{
   for(int i=0;i<ArraySize(g_pages);i++)
      g_pages[i].Update();
}

void OnDeinit(const int reason)
{
   EventKillTimer();

   for(int i=0;i<ArraySize(g_pages);i++)
   {
      PrintFormat("M08-002-002 Page shutdown: %s | active=%s | sections=%d | revision=%I64u",
                  g_pages[i].Name(),
                  g_pages[i].IsActive() ? "true" : "false",
                  g_pages[i].SectionCount(),
                  g_pages[i].Revision());
      g_pages[i].Shutdown();
   }

   PrintFormat("M08-002-002 PAGE SANDBOX OFFLINE reason=%d",reason);
}
