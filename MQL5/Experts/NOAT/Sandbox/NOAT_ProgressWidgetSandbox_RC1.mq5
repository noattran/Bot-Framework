#property strict
#property version "1.00"

#include "../../../Include/NOAT/Presentation/Dashboard/Widgets/NOAT_ProgressWidget.mqh"
#define STRESS_ITERATIONS 1000
CNOAT_ProgressWidget g_progress;
int g_step=0;

int OnInit()
{
   if(!g_progress.Initialize("RISK_LOAD")) return INIT_FAILED;
   if(!g_progress.AttachOwnerUid(3001)) return INIT_FAILED;
   if(!g_progress.SetRect(10,10,300,24)) return INIT_FAILED;
   if(!g_progress.SetRange(0.0,100.0)) return INIT_FAILED;

   ulong r=g_progress.Revision();
   for(int i=0;i<STRESS_ITERATIONS;i++)
   {
      if(!g_progress.SetValue((double)(i%101))) return INIT_FAILED;
      if(!g_progress.Update()) return INIT_FAILED;
   }
   if(g_progress.Revision()!=r) return INIT_FAILED;
   PrintFormat("M08-002-011 STRESS PASS iterations=%d revision=%I64u",STRESS_ITERATIONS,r);

   r=g_progress.Revision();
   if(!g_progress.SetDecimals(1)) return INIT_FAILED;
   if(g_progress.Revision()!=r+1) return INIT_FAILED;
   Print("M08-002-011 DIRTY SEMANTICS PASS");

   EventSetTimer(2);
   Print("M08-002-011 PROGRESS WIDGET SANDBOX ONLINE");
   return INIT_SUCCEEDED;
}
void OnTimer()
{
   g_progress.SetValue((double)(g_step%121));
   g_progress.Update();
   PrintFormat("M08-002-011 Progress updated: value=%.2f percent=%.2f text=%s revision=%I64u mutation=%s render=%s",
               g_progress.Value(),g_progress.Percent(),g_progress.DisplayText(),
               g_progress.Revision(),g_progress.LastProgressMutationText(),
               g_progress.LastRenderResultText());
   g_step+=13;
}
void OnTick(){ g_progress.Update(); }
void OnDeinit(const int reason){ EventKillTimer(); g_progress.Shutdown(); }
