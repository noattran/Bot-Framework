#property strict
#property version "1.00"
#property description "NOAT M08-002-007 HorizontalLayout compile test"

#include "../../../Include/NOAT/Presentation/Dashboard/Layout/NOAT_HorizontalLayout.mqh"

CNOAT_HorizontalLayout g_layout;

int OnInit()
{
   if(!g_layout.Initialize("toolbar_horizontal"))
      return INIT_FAILED;

   if(!g_layout.AttachOwnerUid(601))
      return INIT_FAILED;

   if(!g_layout.SetBounds(10,10,300,80))
      return INIT_FAILED;

   if(!g_layout.SetPadding(8,8,8,8))
      return INIT_FAILED;

   if(!g_layout.SetGap(4))
      return INIT_FAILED;

   if(!g_layout.AddItem(2001))
      return INIT_FAILED;

   if(!g_layout.SetItemPreferredSize(
         2001,
         NOAT_LAYOUT_SIZE_MODE_FIXED,80,
         NOAT_LAYOUT_SIZE_MODE_FILL,0))
      return INIT_FAILED;

   if(!g_layout.SetItemMinSize(2001,40,20))
      return INIT_FAILED;

   if(!g_layout.Update())
      return INIT_FAILED;

   SNOAT_LayoutItem item;
   if(!g_layout.GetItem(2001,item))
      return INIT_FAILED;

   if(item.assigned_rect.width!=80)
      return INIT_FAILED;

   return INIT_SUCCEEDED;
}

void OnDeinit(const int reason)
{
   g_layout.Shutdown();
}

void OnTick()
{
}
