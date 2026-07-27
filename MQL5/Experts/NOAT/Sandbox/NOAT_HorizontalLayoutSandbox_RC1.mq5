#property strict
#property version "1.00"
#property description "NOAT M08-002-007 HorizontalLayout runtime sandbox"

#include "../../../Include/NOAT/Presentation/Dashboard/Layout/NOAT_HorizontalLayout.mqh"

#define NOAT_HORIZONTAL_STRESS_ITERATIONS 1000
#define NOAT_HORIZONTAL_ITEM_COUNT           5

CNOAT_HorizontalLayout g_layout;
int                    g_step=0;

bool Check(const bool condition,const string operation)
{
   if(condition)
      return true;

   Print("M08-002-007 FAIL: ",operation,
         " | error=",g_layout.LastError());
   return false;
}

bool AddFixedItem(const int uid,
                  const int width,
                  const ENUM_NOAT_LAYOUT_ALIGN align,
                  const int height)
{
   if(!Check(g_layout.AddItem(uid),"Add fixed item"))
      return false;

   if(!Check(g_layout.SetItemPreferredSize(
         uid,
         NOAT_LAYOUT_SIZE_MODE_FIXED,width,
         NOAT_LAYOUT_SIZE_MODE_FIXED,height),
         "Set fixed policy"))
      return false;

   if(!Check(g_layout.SetItemMinSize(uid,10,20),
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
                 const int min_width,
                 const int max_width,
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

   if(!Check(g_layout.SetItemMinSize(uid,min_width,20),
             "Set fill min size"))
      return false;

   if(!Check(g_layout.SetItemMaxSize(
         uid,max_width,0,max_unbounded,true),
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
   int previous_right=-1;
   const int content_right=
      g_layout.X()+g_layout.Width()-g_layout.PaddingRight();

   for(int i=0;i<g_layout.ItemCount();i++)
   {
      const int uid=g_layout.ItemUid(i);
      SNOAT_LayoutItem item;

      if(!g_layout.GetItem(uid,item))
         return false;

      if(!item.visible)
         continue;

      const int left=item.assigned_rect.x;
      const int right=left+item.assigned_rect.width;

      if(item.assigned_rect.width<0 ||
         item.assigned_rect.height<0)
      {
         Print("M08-002-007 FAIL: negative assigned size");
         return false;
      }

      if(previous_right>=0 && left<previous_right)
      {
         Print("M08-002-007 FAIL: horizontal overlap detected");
         return false;
      }

      if(right>content_right)
      {
         Print("M08-002-007 FAIL: item exceeds content bounds");
         return false;
      }

      previous_right=right;
   }

   return true;
}

bool ValidateExpectedInitialLayout()
{
   SNOAT_LayoutItem fixed_item;
   SNOAT_LayoutItem auto_item;
   SNOAT_LayoutItem fill_one;
   SNOAT_LayoutItem fill_two;

   if(!g_layout.GetItem(2001,fixed_item)) return false;
   if(!g_layout.GetItem(2002,auto_item)) return false;
   if(!g_layout.GetItem(2003,fill_one)) return false;
   if(!g_layout.GetItem(2004,fill_two)) return false;

   if(fixed_item.assigned_rect.width!=80)
   {
      PrintFormat("M08-002-007 FAIL: fixed width=%d",
                  fixed_item.assigned_rect.width);
      return false;
   }

   if(auto_item.assigned_rect.width!=70)
   {
      PrintFormat("M08-002-007 FAIL: auto width=%d",
                  auto_item.assigned_rect.width);
      return false;
   }

   if(fill_two.assigned_rect.width<
      fill_one.assigned_rect.width)
   {
      Print("M08-002-007 FAIL: weight 2 item is smaller than weight 1 item");
      return false;
   }

   PrintFormat("M08-002-007 INITIAL LAYOUT PASS fixed=%d auto=%d fill1=%d fill2=%d overflow=%s",
               fixed_item.assigned_rect.width,
               auto_item.assigned_rect.width,
               fill_one.assigned_rect.width,
               fill_two.assigned_rect.width,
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
       iteration<NOAT_HORIZONTAL_STRESS_ITERATIONS;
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
         Print("M08-002-007 FAIL: non-deterministic assigned rect");
         return false;
      }
   }

   PrintFormat("M08-002-007 DETERMINISM PASS iterations=%d revision=%I64u",
               NOAT_HORIZONTAL_STRESS_ITERATIONS,
               g_layout.Revision());

   return true;
}

int OnInit()
{
   if(!Check(g_layout.Initialize("TOOLBAR_HORIZONTAL"),
             "Initialize"))
      return INIT_FAILED;

   if(!Check(g_layout.AttachOwnerUid(601),
             "Attach owner"))
      return INIT_FAILED;

   if(!Check(g_layout.SetBounds(20,20,500,120),
             "Set bounds"))
      return INIT_FAILED;

   if(!Check(g_layout.SetPadding(10,10,10,10),
             "Set padding"))
      return INIT_FAILED;

   if(!Check(g_layout.SetGap(6),
             "Set gap"))
      return INIT_FAILED;

   if(!AddFixedItem(2001,80,
                    NOAT_LAYOUT_ALIGN_START,40))
      return INIT_FAILED;

   if(!AddAutoItem(2002,70,30,
                   NOAT_LAYOUT_ALIGN_CENTER))
      return INIT_FAILED;

   if(!AddFillItem(2003,1.0,40,0,true))
      return INIT_FAILED;

   if(!AddFillItem(2004,2.0,40,180,false))
      return INIT_FAILED;

   if(!AddFixedItem(2005,60,
                    NOAT_LAYOUT_ALIGN_END,28))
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

   PrintFormat("M08-002-007 HORIZONTAL LAYOUT SANDBOX ONLINE items=%d used=%d content=%d overflow=%s",
               g_layout.ItemCount(),
               g_layout.UsedWidth(),
               g_layout.ContentWidth(),
               g_layout.HasOverflow() ? "true" : "false");

   return INIT_SUCCEEDED;
}

void OnTimer()
{
   const int uid=2001+(g_step%NOAT_HORIZONTAL_ITEM_COUNT);
   const bool visible=(g_step%2==0);

   Check(g_layout.SetItemVisible(uid,visible),
         "Set item visibility");

   if((g_step%4)==0)
   {
      const int new_width=360+(g_step%3)*80;

      Check(g_layout.SetBounds(20,20,new_width,120),
            "Resize layout");
   }

   Check(g_layout.Update(),"Timer reflow");

   if(!ValidateNoOverlapAndBounds())
   {
      Print("M08-002-007 FAIL: timer validation");
      ExpertRemove();
      return;
   }

   PrintFormat("M08-002-007 Horizontal updated: uid=%d visible=%s used=%d content=%d overflow=%s revision=%I64u layout=%s",
               uid,
               visible ? "true" : "false",
               g_layout.UsedWidth(),
               g_layout.ContentWidth(),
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

   PrintFormat("M08-002-007 HORIZONTAL LAYOUT SANDBOX OFFLINE items=%d revision=%I64u reason=%d",
               g_layout.ItemCount(),
               g_layout.Revision(),
               reason);

   g_layout.Shutdown();
}
