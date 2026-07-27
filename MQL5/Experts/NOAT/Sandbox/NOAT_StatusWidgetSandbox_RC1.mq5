#property strict
#property version "1.00"

#include "../../../Include/NOAT/Presentation/Dashboard/Widgets/NOAT_StatusWidget.mqh"
#define STATUS_COUNT 4
#define STRESS_ITERATIONS 1000
CNOAT_StatusWidget g_statuses[STATUS_COUNT];
int g_step=0;

bool InitStatus(const int i,const string id)
{
   if(!g_statuses[i].Initialize(id,"")) return false;
   if(!g_statuses[i].AttachOwnerUid(2000+i)) return false;
   if(!g_statuses[i].SetRect(10,10+i*30,260,26)) return false;
   return g_statuses[i].Update();
}

bool TransitionTest()
{
   ENUM_NOAT_STATUS_CODE states[]={
      NOAT_STATUS_UNKNOWN,NOAT_STATUS_PASS,NOAT_STATUS_WAIT,
      NOAT_STATUS_BLOCK,NOAT_STATUS_WARNING,NOAT_STATUS_ERROR,
      NOAT_STATUS_OFFLINE
   };

   ulong r=g_statuses[0].Revision();
   for(int i=0;i<ArraySize(states);i++)
   {
      if(!g_statuses[0].SetStatus(states[i])) return false;
      if(!g_statuses[0].SetMessage(g_statuses[0].StatusText())) return false;
      if(!g_statuses[0].Update()) return false;
   }
   if(g_statuses[0].Revision()!=r) return false;
   Print("M08-002-010 STATUS TRANSITION PASS");
   return true;
}

bool DirtyTest()
{
   ulong r=g_statuses[1].Revision();
   if(!g_statuses[1].SetMessage("BLOCK: spread too high")) return false;
   if(g_statuses[1].Revision()!=r) return false;
   if(!g_statuses[1].IsStateDirty()) return false;
   if(!g_statuses[1].Update()) return false;

   r=g_statuses[1].Revision();
   if(!g_statuses[1].SetIconSize(18)) return false;
   if(g_statuses[1].Revision()!=r+1) return false;
   if(!g_statuses[1].IsLayoutDirty()) return false;
   if(!g_statuses[1].Update()) return false;
   Print("M08-002-010 DIRTY SEMANTICS PASS");
   return true;
}

bool StressTest()
{
   ulong r=g_statuses[2].Revision();
   for(int i=0;i<STRESS_ITERATIONS;i++)
   {
      if(!g_statuses[2].SetStatus((ENUM_NOAT_STATUS_CODE)(i%7))) return false;
      if(!g_statuses[2].SetMessage(StringFormat("Status %d",i))) return false;
      if(!g_statuses[2].Update()) return false;
   }
   if(g_statuses[2].Revision()!=r) return false;
   PrintFormat("M08-002-010 STRESS PASS iterations=%d revision=%I64u",STRESS_ITERATIONS,r);
   return true;
}

int OnInit()
{
   if(!InitStatus(0,"DECISION")) return INIT_FAILED;
   if(!InitStatus(1,"RISK")) return INIT_FAILED;
   if(!InitStatus(2,"ENGINE")) return INIT_FAILED;
   if(!InitStatus(3,"CONNECTION")) return INIT_FAILED;
   if(!TransitionTest()) return INIT_FAILED;
   if(!DirtyTest()) return INIT_FAILED;
   if(!StressTest()) return INIT_FAILED;
   EventSetTimer(2);
   Print("M08-002-010 STATUS WIDGET SANDBOX ONLINE");
   return INIT_SUCCEEDED;
}
void OnTimer()
{
   int i=g_step%STATUS_COUNT;
   ENUM_NOAT_STATUS_CODE s=(ENUM_NOAT_STATUS_CODE)(g_step%7);
   g_statuses[i].SetStatus(s);
   g_statuses[i].SetMessage(g_statuses[i].StatusText());
   g_statuses[i].Update();
   PrintFormat("M08-002-010 Status updated: %s | status=%s | message=%s | revision=%I64u | status_mutation=%s | widget_mutation=%s | render=%s",
               g_statuses[i].Id(),g_statuses[i].StatusText(),g_statuses[i].Message(),
               g_statuses[i].Revision(),g_statuses[i].LastStatusMutationText(),
               g_statuses[i].LastMutationReasonText(),g_statuses[i].LastRenderResultText());
   g_step++;
}
void OnTick(){ for(int i=0;i<STATUS_COUNT;i++) g_statuses[i].Update(); }
void OnDeinit(const int reason){ EventKillTimer(); for(int i=0;i<STATUS_COUNT;i++) g_statuses[i].Shutdown(); }
