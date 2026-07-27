#property strict
#property version "1.00"
#property description "NOAT M08-002-004 WidgetBase RC2 runtime sandbox"

#include "../../../Include/NOAT/Presentation/Dashboard/Widgets/NOAT_WidgetBase.mqh"

#define NOAT_WIDGET_SANDBOX_COUNT        5
#define NOAT_WIDGET_SANDBOX_TIMER_SEC    2
#define NOAT_WIDGET_STRESS_ITERATIONS 1000

CNOAT_WidgetBase g_widgets[NOAT_WIDGET_SANDBOX_COUNT];
int              g_step=0;

bool Check(const bool condition,const string operation,const int index=-1)
{
   if(condition)
      return true;

   string error="";
   if(index>=0 && index<ArraySize(g_widgets))
      error=g_widgets[index].LastError();

   Print("M08-002-004 RC2 FAIL: ",operation," | error=",error);
   return false;
}

bool InitWidget(const int index,
                const string id,
                const ENUM_NOAT_WIDGET_TYPE type,
                const int owner_uid)
{
   if(!Check(g_widgets[index].Initialize(id,type),"Initialize "+id,index))
      return false;

   if(!Check(g_widgets[index].AttachOwnerUid(owner_uid),
             "Attach owner "+id,index))
      return false;

   if(!Check(g_widgets[index].SetRect(10,10+(index*30),220,24),
             "Set rect "+id,index))
      return false;

   if(!Check(g_widgets[index].SetMargin(2,2,2,2),
             "Set margin "+id,index))
      return false;

   if(!Check(g_widgets[index].SetPadding(4,2,4,2),
             "Set padding "+id,index))
      return false;

   if(!Check(g_widgets[index].Update(),"Initial update "+id,index))
      return false;

   PrintFormat("M08-002-004 RC2 Widget ready: %s | owner_uid=%d | revision=%I64u | mutation=%s | render=%s",
               g_widgets[index].Id(),
               g_widgets[index].OwnerUid(),
               g_widgets[index].Revision(),
               g_widgets[index].LastMutationReasonText(),
               g_widgets[index].LastRenderResultText());
   return true;
}

bool RunContractChecks()
{
   CNOAT_WidgetBase probe;

   if(probe.Initialize("",NOAT_WIDGET_TYPE_LABEL))
   {
      Print("M08-002-004 RC2 FAIL: empty widget id accepted");
      return false;
   }

   if(probe.Initialize("INVALID",NOAT_WIDGET_TYPE_UNKNOWN))
   {
      Print("M08-002-004 RC2 FAIL: unknown widget type accepted");
      return false;
   }

   if(!probe.Initialize("PROBE",NOAT_WIDGET_TYPE_CUSTOM))
   {
      Print("M08-002-004 RC2 FAIL: valid probe init rejected");
      return false;
   }

   if(probe.AttachOwnerUid(-1))
   {
      Print("M08-002-004 RC2 FAIL: negative owner uid accepted");
      return false;
   }

   if(!probe.AttachOwnerUid(99))
   {
      Print("M08-002-004 RC2 FAIL: valid owner uid rejected");
      return false;
   }

   if(probe.AttachOwnerUid(100))
   {
      Print("M08-002-004 RC2 FAIL: second owner accepted");
      return false;
   }

   if(!probe.DetachOwnerUid())
   {
      Print("M08-002-004 RC2 FAIL: owner detach rejected");
      return false;
   }

   if(!probe.AttachOwnerUid(100))
   {
      Print("M08-002-004 RC2 FAIL: reattach after detach rejected");
      return false;
   }

   if(probe.SetPosition(-1,0))
   {
      Print("M08-002-004 RC2 FAIL: negative position accepted");
      return false;
   }

   if(probe.SetSize(-1,10))
   {
      Print("M08-002-004 RC2 FAIL: negative size accepted");
      return false;
   }

   probe.Shutdown();
   return true;
}

bool RunMutationRenderChecks()
{
   if(!g_widgets[1].SetPosition(25,g_widgets[1].Y()))
      return false;

   if(g_widgets[1].LastMutationReason()!=NOAT_WIDGET_MUTATION_POSITION)
   {
      Print("M08-002-004 RC2 FAIL: mutation reason lost before render");
      return false;
   }

   if(!g_widgets[1].Update())
      return false;

   if(g_widgets[1].LastMutationReason()!=NOAT_WIDGET_MUTATION_POSITION)
   {
      Print("M08-002-004 RC2 FAIL: render overwrote mutation reason");
      return false;
   }

   if(g_widgets[1].LastRenderResult()!=NOAT_WIDGET_RENDER_SUCCESS)
   {
      Print("M08-002-004 RC2 FAIL: render result is not SUCCESS");
      return false;
   }

   PrintFormat("M08-002-004 RC2 MUTATION/RENDER PASS mutation=%s render=%s",
               g_widgets[1].LastMutationReasonText(),
               g_widgets[1].LastRenderResultText());
   return true;
}

bool RunStressTest()
{
   const ulong revision=g_widgets[0].Revision();

   for(int i=0;i<NOAT_WIDGET_STRESS_ITERATIONS;i++)
   {
      if(!g_widgets[0].MarkStateDirty())
         return false;

      if(!g_widgets[0].Update())
         return false;
   }

   if(g_widgets[0].Revision()!=revision)
   {
      PrintFormat("M08-002-004 RC2 FAIL: state refresh changed revision initial=%I64u final=%I64u",
                  revision,g_widgets[0].Revision());
      return false;
   }

   if(g_widgets[0].LastMutationReason()!=NOAT_WIDGET_MUTATION_STATE_DIRTY)
   {
      Print("M08-002-004 RC2 FAIL: stress mutation reason mismatch");
      return false;
   }

   if(g_widgets[0].LastRenderResult()!=NOAT_WIDGET_RENDER_SUCCESS)
   {
      Print("M08-002-004 RC2 FAIL: stress render result mismatch");
      return false;
   }

   PrintFormat("M08-002-004 RC2 STRESS PASS iterations=%d revision=%I64u mutation=%s render=%s",
               NOAT_WIDGET_STRESS_ITERATIONS,
               g_widgets[0].Revision(),
               g_widgets[0].LastMutationReasonText(),
               g_widgets[0].LastRenderResultText());
   return true;
}

int OnInit()
{
   if(!InitWidget(0,"TITLE",NOAT_WIDGET_TYPE_LABEL,1001))
      return INIT_FAILED;

   if(!InitWidget(1,"SYMBOL",NOAT_WIDGET_TYPE_VALUE,1001))
      return INIT_FAILED;

   if(!InitWidget(2,"STATUS",NOAT_WIDGET_TYPE_STATUS,1001))
      return INIT_FAILED;

   if(!InitWidget(3,"LOAD",NOAT_WIDGET_TYPE_PROGRESS,1001))
      return INIT_FAILED;

   if(!InitWidget(4,"SEPARATOR",NOAT_WIDGET_TYPE_SEPARATOR,1001))
      return INIT_FAILED;

   if(!RunContractChecks())
      return INIT_FAILED;

   if(!RunMutationRenderChecks())
      return INIT_FAILED;

   if(!RunStressTest())
      return INIT_FAILED;

   EventSetTimer(NOAT_WIDGET_SANDBOX_TIMER_SEC);

   PrintFormat("M08-002-004 RC2 WIDGETBASE SANDBOX ONLINE widgets=%d",
               ArraySize(g_widgets));
   return INIT_SUCCEEDED;
}

void OnTimer()
{
   const int index=g_step%ArraySize(g_widgets);

   const bool visible=(g_step%2==0);
   Check(g_widgets[index].SetVisible(visible),
         "Set visibility",index);

   const bool enabled=(g_step%3!=0);
   Check(g_widgets[index].SetEnabled(enabled),
         "Set enabled",index);

   const int next_x=10+((g_step%5)*5);
   Check(g_widgets[index].SetPosition(next_x,g_widgets[index].Y()),
         "Set position",index);

   Check(g_widgets[index].Update(),
         "Update widget",index);

   PrintFormat("M08-002-004 RC2 Widget updated: %s | enabled=%s | visible=%s | x=%d | revision=%I64u | mutation=%s | render=%s",
               g_widgets[index].Id(),
               g_widgets[index].IsEnabled() ? "true" : "false",
               g_widgets[index].IsVisible() ? "true" : "false",
               g_widgets[index].X(),
               g_widgets[index].Revision(),
               g_widgets[index].LastMutationReasonText(),
               g_widgets[index].LastRenderResultText());

   g_step++;
}

void OnTick()
{
   for(int i=0;i<ArraySize(g_widgets);i++)
      g_widgets[i].Update();
}

void OnDeinit(const int reason)
{
   EventKillTimer();

   for(int i=0;i<ArraySize(g_widgets);i++)
   {
      PrintFormat("M08-002-004 RC2 Widget shutdown: %s | owner_uid=%d | revision=%I64u",
                  g_widgets[i].Id(),
                  g_widgets[i].OwnerUid(),
                  g_widgets[i].Revision());

      g_widgets[i].Shutdown();
   }

   PrintFormat("M08-002-004 RC2 WIDGETBASE SANDBOX OFFLINE reason=%d",reason);
}
