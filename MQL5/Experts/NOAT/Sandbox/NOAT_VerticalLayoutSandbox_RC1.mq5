#property strict
#property version "1.00"
#property description "NOAT M08-002-006 VerticalLayout runtime sandbox"

#include "../../../Include/NOAT/Presentation/Dashboard/Layout/NOAT_VerticalLayout.mqh"

#define NOAT_VERTICAL_STRESS_ITERATIONS 1000
#define NOAT_VERTICAL_ITEM_COUNT           5

CNOAT_VerticalLayout g_layout;
int                  g_step=0;

bool Check(const bool condition,const string operation)
{
   if(condition)
      return true;

   Print("M08-002-006 FAIL: ",operation,
         " | error=",g_layout.LastError());
   return false;
}

bool AddFixedItem(const int uid,
                  const int height,
                  const ENUM_NOAT_LAYOUT_ALIGN align,
                  const int width)
{
   if(!Check(g_layout.AddItem(uid),"Add fixed item"))
      return false;

   if(!Check(g_layout.SetItemPreferredSize(
         uid,
         NOAT_LAYOUT_SIZE_MODE_FIXED,width,
         NOAT_LAYOUT_SIZE_MODE_FIXED,height),
         "Set fixed policy"))
      return false;

   if(!Check(g_layout.SetItemMinSize(uid,20,10),
             "Set fixed min size"))
      return false;

   if(!Check(g_layout.SetItemAlign(uid,align),
             "Set fixed align"))
      return false;

   return true;
}

bool AddAutoItem(const int uid,
                 const int min_width,
                 const int min_height,
                 const ENUM_NOAT_LAYOUT_ALIGN align)
{
   if(!Check(g_layout.AddItem(uid),"Add auto item"))
      return false;

   if(!Check(g_layout.SetItemPreferredSize(
         uid,
         NOAT_LAYOUT_SIZE_MODE_AUTO,0,
         NOAT_LAYOUT_SIZE_MODE_AUTO,0),
         "Set auto policy"))
      return false;

   if(!Check(g_layout.SetItemMinSize(uid,min_width,min_height),
             "Set auto min size"))
      return false;

   if(!Check(g_layout.SetItemAlign(uid,align),
             "Set auto align"))
      return false;

   return true;
}

bool AddFillItem(const int uid,
                 const double weight,
                 const int min_height,
                 const int max_height,
                 const bool max_unbounded)
{
   if(!Check(g_layout.AddItem(uid),"Add fill item"))
      return false;

   if(!Check(g_layout.SetItemPreferredSize(
         uid,
         NOAT_LAYOUT_SIZE_MODE_FILL,0,
         NOAT_LAYOUT_SIZE_MODE_FILL,0),
         "Set fill policy"))
      return false;

   if(!Check(g_layout.SetItemMinSize(uid,20,min_height),
             "Set fill min size"))
      return false;

   if(!Check(g_layout.SetItemMaxSize(
         uid,0,max_height,true,max_unbounded),
         "Set fill max size"))
      return false;

   if(!Check(g_layout.SetItemWeight(uid,weight),
             "Set fill weight"))
      return false;

   if(!Check(g_layout.SetItemAlign(
         uid,NOAT_LAYOUT_ALIGN_STRETCH),
         "Set fill align"))
      return false;

   return true;
}

bool ValidateNoOverlapAndBounds()
{
   int previous_bottom=-1;
   const int content_bottom=
      g_layout.Y()+g_layout.Height()-g_layout.PaddingBottom();

   for(int i=0;i<g_layout.ItemCount();i++)
   {
      const int uid=g_layout.ItemUid(i);
      SNOAT_LayoutItem item;

      if(!g_layout.GetItem(uid,item))
         return false;

      if(!item.visible)
         continue;

      const int top=item.assigned_rect.y;
      const int bottom=top+item.assigned_rect.height;

      if(item.assigned_rect.width<0 ||
         item.assigned_rect.height<0)
      {
         Print("M08-002-006 FAIL: negative assigned size");
         return false;
      }

      if(previous_bottom>=0 && top<previous_bottom)
      {
         Print("M08-002-006 FAIL: vertical overlap detected");
         return false;
      }

      if(bottom>content_bottom)
      {
         Print("M08-002-006 FAIL: item exceeds content bounds");
         return false;
      }

      previous_bottom=bottom;
   }

   return true;
}

bool ValidateExpectedInitialLayout()
{
   SNOAT_LayoutItem title;
   SNOAT_LayoutItem auto_item;
   SNOAT_LayoutItem fill_one;
   SNOAT_LayoutItem fill_two;

   if(!g_layout.GetItem(1001,title)) return false;
   if(!g_layout.GetItem(1002,auto_item)) return false;
   if(!g_layout.GetItem(1003,fill_one)) return false;
   if(!g_layout.GetItem(1004,fill_two)) return false;

   if(title.assigned_rect.height!=24)
   {
      PrintFormat("M08-002-006 FAIL: title height=%d",
                  title.assigned_rect.height);
      return false;
   }

   if(auto_item.assigned_rect.height!=20)
   {
      PrintFormat("M08-002-006 FAIL: auto height=%d",
                  auto_item.assigned_rect.height);
      return false;
   }

   if(fill_two.assigned_rect.height<
      fill_one.assigned_rect.height)
   {
      Print("M08-002-006 FAIL: weight 2 item is smaller than weight 1 item");
      return false;
   }

   PrintFormat("M08-002-006 INITIAL LAYOUT PASS fixed=%d auto=%d fill1=%d fill2=%d overflow=%s",
               title.assigned_rect.height,
               auto_item.assigned_rect.height,
               fill_one.assigned_rect.height,
               fill_two.assigned_rect.height,
               g_layout.HasOverflow() ? "true" : "false");
   return true;
}

bool RunDeterminismTest()
{
   SNOAT_LayoutRect before[];
   ArrayResize(before,g_layout.ItemCount());

   for(int i=0;i<g_layout.ItemCount();i++)
   {
      SNOAT_LayoutItem item;
      if(!g_layout.GetItem(g_layout.ItemUid(i),item))
         return false;
      before[i]=item.assigned_rect;
   }

   for(int iteration=0;
       iteration<NOAT_VERTICAL_STRESS_ITERATIONS;
       iteration++)
   {
      if(!g_layout.MarkStateDirty())
         return false;

      if(!g_layout.Update())
         return false;
   }

   for(int i=0;i<g_layout.ItemCount();i++)
   {
      SNOAT_LayoutItem item;
      if(!g_layout.GetItem(g_layout.ItemUid(i),item))
         return false;

      if(item.assigned_rect.x!=before[i].x ||
         item.assigned_rect.y!=before[i].y ||
         item.assigned_rect.width!=before[i].width ||
         item.assigned_rect.height!=before[i].height)
      {
         Print("M08-002-006 FAIL: non-deterministic assigned rect");
         return false;
      }
   }

   PrintFormat("M08-002-006 DETERMINISM PASS iterations=%d revision=%I64u",
               NOAT_VERTICAL_STRESS_ITERATIONS,
               g_layout.Revision());
   return true;
}

int OnInit()
{
   if(!Check(g_layout.Initialize("OVERVIEW_VERTICAL"),
             "Initialize"))
      return INIT_FAILED;

   if(!Check(g_layout.AttachOwnerUid(501),
             "Attach owner"))
      return INIT_FAILED;

   if(!Check(g_layout.SetBounds(20,20,360,300),
             "Set bounds"))
      return INIT_FAILED;

   if(!Check(g_layout.SetPadding(10,10,10,10),
             "Set padding"))
      return INIT_FAILED;

   if(!Check(g_layout.SetGap(6),
             "Set gap"))
      return INIT_FAILED;

   if(!AddFixedItem(1001,24,
                    NOAT_LAYOUT_ALIGN_START,180))
      return INIT_FAILED;

   if(!AddAutoItem(1002,120,20,
                   NOAT_LAYOUT_ALIGN_CENTER))
      return INIT_FAILED;

   if(!AddFillItem(1003,1.0,30,0,true))
      return INIT_FAILED;

   if(!AddFillItem(1004,2.0,30,140,false))
      return INIT_FAILED;

   if(!AddFixedItem(1005,18,
                    NOAT_LAYOUT_ALIGN_END,100))
      return INIT_FAILED;

   if(!Check(g_layout.Update(),
             "Initial reflow"))
      return INIT_FAILED;

   if(!ValidateNoOverlapAndBounds())
      return INIT_FAILED;

   if(!ValidateExpectedInitialLayout())
      return INIT_FAILED;

   if(!RunDeterminismTest())
      return INIT_FAILED;

   EventSetTimer(2);

   PrintFormat("M08-002-006 VERTICAL LAYOUT SANDBOX ONLINE items=%d used=%d content=%d overflow=%s",
               g_layout.ItemCount(),
               g_layout.UsedHeight(),
               g_layout.ContentHeight(),
               g_layout.HasOverflow() ? "true" : "false");

   return INIT_SUCCEEDED;
}

void OnTimer()
{
   const int uid=1001+(g_step%NOAT_VERTICAL_ITEM_COUNT);
   const bool visible=(g_step%2==0);

   Check(g_layout.SetItemVisible(uid,visible),
         "Set item visibility");

   if((g_step%4)==0)
   {
      const int new_height=220+(g_step%3)*40;
      Check(g_layout.SetBounds(20,20,360,new_height),
            "Resize layout");
   }

   Check(g_layout.Update(),"Timer reflow");

   if(!ValidateNoOverlapAndBounds())
   {
      Print("M08-002-006 FAIL: timer validation");
      ExpertRemove();
      return;
   }

   PrintFormat("M08-002-006 Vertical updated: uid=%d visible=%s used=%d content=%d overflow=%s revision=%I64u layout=%s",
               uid,
               visible ? "true" : "false",
               g_layout.UsedHeight(),
               g_layout.ContentHeight(),
               g_layout.HasOverflow() ? "true" : "false",
               g_layout.Revision(),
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

   PrintFormat("M08-002-006 VERTICAL LAYOUT SANDBOX OFFLINE items=%d revision=%I64u reason=%d",
               g_layout.ItemCount(),
               g_layout.Revision(),
               reason);

   g_layout.Shutdown();
}
