#property strict
#property version   "001.000"
#property description "NOAT M08-002-003 Section runtime sandbox"

#include "../../../Include/NOAT/Presentation/Dashboard/NOAT_Section.mqh"

#define NOAT_SECTION_SANDBOX_COUNT        4
#define NOAT_SECTION_SANDBOX_TIMER_SEC    2
#define NOAT_SECTION_STRESS_ITERATIONS 1000

CNOAT_Section g_sections[NOAT_SECTION_SANDBOX_COUNT];
int           g_active_index=0;
int           g_step=0;

bool Check(const bool condition,const string operation,const int section_index=-1)
{
   if(condition)
      return true;

   string error="";
   if(section_index>=0 && section_index<ArraySize(g_sections))
      error=g_sections[section_index].LastError();

   Print("M08-002-003 FAIL: ",operation," | error=",error);
   return false;
}

bool InitializeSection(const int index,const string name)
{
   if(!Check(g_sections[index].Initialize(name),"Initialize "+name,index))
      return false;

   if(!Check(g_sections[index].AddWidget("TITLE"),"Add TITLE",index))
      return false;

   if(!Check(g_sections[index].AddWidget("VALUE_1"),"Add VALUE_1",index))
      return false;

   if(!Check(g_sections[index].AddWidget("VALUE_2"),"Add VALUE_2",index))
      return false;

   if(!Check(g_sections[index].Update(),"Initial Update "+name,index))
      return false;

   PrintFormat("M08-002-003 Section ready: %s | widgets=%d | dirty=%s | revision=%I64u",
               g_sections[index].Name(),
               g_sections[index].WidgetCount(),
               g_sections[index].IsDirty() ? "true" : "false",
               g_sections[index].Revision());
   return true;
}

bool SwitchSection(const int next_index)
{
   if(next_index<0 || next_index>=ArraySize(g_sections))
      return false;

   if(next_index==g_active_index)
      return true;

   if(!Check(g_sections[g_active_index].Deactivate(),
             "Deactivate current",g_active_index))
      return false;

   if(!Check(g_sections[next_index].Activate(),
             "Activate next",next_index))
      return false;

   if(!Check(g_sections[g_active_index].Update(),
             "Update old section",g_active_index))
      return false;

   if(!Check(g_sections[next_index].Update(),
             "Update new section",next_index))
      return false;

   g_active_index=next_index;

   PrintFormat("M08-002-003 Section switched: %s | active=%s | visible=%s | dirty=%s | reason=%s | revision=%I64u",
               g_sections[g_active_index].Name(),
               g_sections[g_active_index].IsActive() ? "true" : "false",
               g_sections[g_active_index].IsVisible() ? "true" : "false",
               g_sections[g_active_index].IsDirty() ? "true" : "false",
               g_sections[g_active_index].LastChangeReasonText(),
               g_sections[g_active_index].Revision());
   return true;
}

bool RunContractChecks()
{
   // Duplicate widget must fail.
   if(g_sections[0].AddWidget("VALUE_1"))
   {
      Print("M08-002-003 FAIL: duplicate widget was accepted");
      return false;
   }

   // Active section cannot be disabled.
   if(g_sections[0].SetEnabled(false))
   {
      Print("M08-002-003 FAIL: active section was disabled");
      return false;
   }

   // Missing widget cannot be changed.
   if(g_sections[0].SetWidgetEnabled("UNKNOWN",false))
   {
      Print("M08-002-003 FAIL: unknown widget was changed");
      return false;
   }

   return true;
}

bool RunStressTest()
{
   const int initial_count=g_sections[0].WidgetCount();

   for(int i=0;i<NOAT_SECTION_STRESS_ITERATIONS;i++)
   {
      if(!g_sections[0].MarkDirty())
         return false;

      if(!g_sections[0].Update())
         return false;

      const bool enabled=(i%2==0);
      if(!g_sections[0].SetWidgetEnabled("VALUE_2",enabled))
         return false;

      if(!g_sections[0].Update())
         return false;
   }

   if(g_sections[0].WidgetCount()!=initial_count)
   {
      PrintFormat("M08-002-003 FAIL: widget count changed during stress test initial=%d final=%d",
                  initial_count,g_sections[0].WidgetCount());
      return false;
   }

   PrintFormat("M08-002-003 STRESS PASS iterations=%d widgets=%d revision=%I64u",
               NOAT_SECTION_STRESS_ITERATIONS,
               g_sections[0].WidgetCount(),
               g_sections[0].Revision());
   return true;
}

int OnInit()
{
   if(!InitializeSection(0,"MARKET"))  return INIT_FAILED;
   if(!InitializeSection(1,"RISK"))    return INIT_FAILED;
   if(!InitializeSection(2,"PNL"))     return INIT_FAILED;
   if(!InitializeSection(3,"DEBUG"))   return INIT_FAILED;

   if(!Check(g_sections[0].Activate(),"Activate MARKET",0))
      return INIT_FAILED;

   if(!Check(g_sections[0].Update(),"Update MARKET",0))
      return INIT_FAILED;

   if(!RunContractChecks())
      return INIT_FAILED;

   if(!RunStressTest())
      return INIT_FAILED;

   EventSetTimer(NOAT_SECTION_SANDBOX_TIMER_SEC);

   PrintFormat("M08-002-003 SECTION SANDBOX ONLINE sections=%d active=%s",
               ArraySize(g_sections),g_sections[g_active_index].Name());
   return INIT_SUCCEEDED;
}

void OnTimer()
{
   const int next_index=(g_active_index+1)%ArraySize(g_sections);
   SwitchSection(next_index);

   const bool visible=(g_step%2==0);
   Check(g_sections[g_active_index].SetVisible(visible),
         "Set section visibility",g_active_index);

   const bool widget_enabled=(g_step%2!=0);
   Check(g_sections[g_active_index].SetWidgetEnabled("VALUE_2",widget_enabled),
         "Set VALUE_2 state",g_active_index);

   Check(g_sections[g_active_index].Update(),
         "Update section state",g_active_index);

   g_step++;
}

void OnTick()
{
   for(int i=0;i<ArraySize(g_sections);i++)
      g_sections[i].Update();
}

void OnDeinit(const int reason)
{
   EventKillTimer();

   for(int i=0;i<ArraySize(g_sections);i++)
   {
      PrintFormat("M08-002-003 Section shutdown: %s | active=%s | visible=%s | widgets=%d | revision=%I64u",
                  g_sections[i].Name(),
                  g_sections[i].IsActive() ? "true" : "false",
                  g_sections[i].IsVisible() ? "true" : "false",
                  g_sections[i].WidgetCount(),
                  g_sections[i].Revision());
      g_sections[i].Shutdown();
   }

   PrintFormat("M08-002-003 SECTION SANDBOX OFFLINE reason=%d",reason);
}
