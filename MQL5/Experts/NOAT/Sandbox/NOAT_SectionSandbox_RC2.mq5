#property strict
#property version "1.00"
#include "../../../Include/NOAT/Presentation/Dashboard/NOAT_Section.mqh"

#define SECTION_COUNT 4
#define STRESS_ITERATIONS 1000

CNOAT_Section g_sections[SECTION_COUNT];
int g_active=0;

bool InitSection(const int index,const string name)
{
   if(!g_sections[index].Initialize(name)) return false;
   if(!g_sections[index].AddWidget("TITLE")) return false;
   if(!g_sections[index].AddWidget("VALUE_1")) return false;
   if(!g_sections[index].AddWidget("VALUE_2")) return false;
   return g_sections[index].Update();
}

bool StressTest()
{
   const ulong revision=g_sections[0].Revision();

   for(int i=0;i<STRESS_ITERATIONS;i++)
   {
      if(!g_sections[0].MarkStateDirty()) return false;
      if(!g_sections[0].Update()) return false;
   }

   if(g_sections[0].Revision()!=revision)
   {
      PrintFormat("RC2 FAIL revision changed: %I64u -> %I64u",revision,g_sections[0].Revision());
      return false;
   }

   PrintFormat("M08-002-003 RC2 STRESS PASS iterations=%d revision=%I64u",
               STRESS_ITERATIONS,g_sections[0].Revision());
   return true;
}

int OnInit()
{
   if(!InitSection(0,"MARKET")) return INIT_FAILED;
   if(!InitSection(1,"RISK")) return INIT_FAILED;
   if(!InitSection(2,"PNL")) return INIT_FAILED;
   if(!InitSection(3,"DEBUG")) return INIT_FAILED;

   if(!g_sections[0].Activate()) return INIT_FAILED;
   if(!g_sections[0].Update()) return INIT_FAILED;
   if(!StressTest()) return INIT_FAILED;

   EventSetTimer(2);
   Print("M08-002-003 RC2 SECTION SANDBOX ONLINE");
   return INIT_SUCCEEDED;
}

void OnTimer()
{
   const int next=(g_active+1)%SECTION_COUNT;
   g_sections[g_active].Deactivate();
   g_sections[next].Activate();
   g_sections[g_active].Update();
   g_sections[next].Update();
   g_active=next;

   PrintFormat("Section switched: %s | revision=%I64u",
               g_sections[g_active].Name(),
               g_sections[g_active].Revision());
}

void OnTick()
{
   for(int i=0;i<SECTION_COUNT;i++) g_sections[i].Update();
}

void OnDeinit(const int reason)
{
   EventKillTimer();
   for(int i=0;i<SECTION_COUNT;i++) g_sections[i].Shutdown();
}
