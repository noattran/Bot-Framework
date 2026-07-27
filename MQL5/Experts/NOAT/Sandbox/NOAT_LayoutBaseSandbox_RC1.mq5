#property strict
#property version "1.00"
#property description "NOAT M08-002-005 LayoutBase runtime sandbox"

#include "../../../Include/NOAT/Presentation/Dashboard/Layout/NOAT_LayoutBase.mqh"

#define NOAT_LAYOUT_STRESS_ITERATIONS 1000

CNOAT_LayoutBase g_layout;
int              g_step=0;

bool Check(const bool condition,const string operation)
{
   if(condition)
      return true;

   Print("M08-002-005 FAIL: ",operation,
         " | error=",g_layout.LastError());
   return false;
}

bool RunContractChecks()
{
   CNOAT_LayoutBase probe;

   if(probe.Initialize("",NOAT_LAYOUT_TYPE_BASE))
   {
      Print("M08-002-005 FAIL: empty id accepted");
      return false;
   }

   if(probe.Initialize("INVALID",NOAT_LAYOUT_TYPE_UNKNOWN))
   {
      Print("M08-002-005 FAIL: unknown type accepted");
      return false;
   }

   if(!probe.Initialize("PROBE",NOAT_LAYOUT_TYPE_BASE))
      return false;

   if(probe.AttachOwnerUid(-1))
   {
      Print("M08-002-005 FAIL: negative owner accepted");
      return false;
   }

   if(!probe.AttachOwnerUid(10))
      return false;

   if(probe.AttachOwnerUid(11))
   {
      Print("M08-002-005 FAIL: second owner accepted");
      return false;
   }

   if(probe.SetBounds(-1,0,100,100))
   {
      Print("M08-002-005 FAIL: negative bounds accepted");
      return false;
   }

   if(probe.SetGap(-1))
   {
      Print("M08-002-005 FAIL: negative gap accepted");
      return false;
   }

   if(probe.AddItem(-1))
   {
      Print("M08-002-005 FAIL: negative widget uid accepted");
      return false;
   }

   if(!probe.AddItem(1))
      return false;

   if(probe.AddItem(1))
   {
      Print("M08-002-005 FAIL: duplicate widget uid accepted");
      return false;
   }

   if(probe.SetItemPreferredSize(1,NOAT_LAYOUT_SIZE_UNBOUNDED,20))
   {
      Print("M08-002-005 FAIL: invalid preferred size accepted");
      return false;
   }

   if(probe.SetItemMinSize(1,-1,0))
   {
      Print("M08-002-005 FAIL: negative min size accepted");
      return false;
   }

   if(probe.SetItemWeight(1,-0.5))
   {
      Print("M08-002-005 FAIL: negative weight accepted");
      return false;
   }

   probe.Shutdown();
   return true;
}

bool RunStressTest()
{
   const ulong revision=g_layout.Revision();

   for(int i=0;i<NOAT_LAYOUT_STRESS_ITERATIONS;i++)
   {
      if(!g_layout.MarkStateDirty())
         return false;

      if(!g_layout.Update())
         return false;
   }

   if(g_layout.Revision()!=revision)
   {
      PrintFormat("M08-002-005 FAIL: state refresh changed revision initial=%I64u final=%I64u",
                  revision,g_layout.Revision());
      return false;
   }

   PrintFormat("M08-002-005 STRESS PASS iterations=%d revision=%I64u mutation=%s layout=%s",
               NOAT_LAYOUT_STRESS_ITERATIONS,
               g_layout.Revision(),
               g_layout.LastMutationReasonText(),
               g_layout.LastLayoutResultText());
   return true;
}

int OnInit()
{
   if(!Check(g_layout.Initialize("OVERVIEW_VERTICAL",
                                 NOAT_LAYOUT_TYPE_BASE),
             "Initialize"))
      return INIT_FAILED;

   if(!Check(g_layout.AttachOwnerUid(501),"Attach owner"))
      return INIT_FAILED;

   if(!Check(g_layout.SetBounds(20,20,360,260),"Set bounds"))
      return INIT_FAILED;

   if(!Check(g_layout.SetPadding(8,8,8,8),"Set padding"))
      return INIT_FAILED;

   if(!Check(g_layout.SetGap(4),"Set gap"))
      return INIT_FAILED;

   for(int i=0;i<5;i++)
   {
      const int uid=1001+i;

      if(!Check(g_layout.AddItem(uid),"Add item"))
         return INIT_FAILED;

      if(!Check(g_layout.SetItemPreferredSize(uid,
                                             NOAT_LAYOUT_SIZE_AUTO,
                                             22+(i*2)),
                "Set preferred size"))
         return INIT_FAILED;

      if(!Check(g_layout.SetItemMinSize(uid,60,18),
                "Set min size"))
         return INIT_FAILED;

      if(!Check(g_layout.SetItemWeight(uid,(double)i),
                "Set weight"))
         return INIT_FAILED;
   }

   if(!Check(g_layout.Update(),"Initial update"))
      return INIT_FAILED;

   if(!RunContractChecks())
      return INIT_FAILED;

   if(!RunStressTest())
      return INIT_FAILED;

   EventSetTimer(2);

   PrintFormat("M08-002-005 LAYOUTBASE SANDBOX ONLINE items=%d revision=%I64u",
               g_layout.ItemCount(),
               g_layout.Revision());
   return INIT_SUCCEEDED;
}

void OnTimer()
{
   const int index=g_step%g_layout.ItemCount();
   const int uid=g_layout.ItemUid(index);

   const bool visible=(g_step%2==0);
   Check(g_layout.SetItemVisible(uid,visible),
         "Set item visible");

   const bool enabled=(g_step%3!=0);
   Check(g_layout.SetItemEnabled(uid,enabled),
         "Set item enabled");

   Check(g_layout.SetItemWeight(uid,(double)(g_step%4)),
         "Set item weight");

   Check(g_layout.Update(),"Update");

   PrintFormat("M08-002-005 Layout updated: item_uid=%d | enabled=%s | visible=%s | revision=%I64u | mutation=%s | layout=%s",
               uid,
               enabled ? "true" : "false",
               visible ? "true" : "false",
               g_layout.Revision(),
               g_layout.LastMutationReasonText(),
               g_layout.LastLayoutResultText());

   g_step++;
}

void OnTick()
{
   g_layout.Update();
}

void OnDeinit(const int reason)
{
   EventKillTimer();

   PrintFormat("M08-002-005 LAYOUTBASE SANDBOX OFFLINE items=%d revision=%I64u reason=%d",
               g_layout.ItemCount(),
               g_layout.Revision(),
               reason);

   g_layout.Shutdown();
}
