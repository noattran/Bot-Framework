#property strict
#property version "1.00"
#property description "NOAT M08-002-006 VerticalLayout compile test"

#include "../../../Include/NOAT/Presentation/Dashboard/Layout/NOAT_VerticalLayout.mqh"

CNOAT_VerticalLayout g_layout;

int OnInit()
{
   if(!g_layout.Initialize("overview_vertical"))
      return INIT_FAILED;

   if(!g_layout.AttachOwnerUid(501))
      return INIT_FAILED;

   if(!g_layout.SetBounds(10,10,300,180))
      return INIT_FAILED;

   if(!g_layout.SetPadding(8,8,8,8))
      return INIT_FAILED;

   if(!g_layout.SetGap(4))
      return INIT_FAILED;

   if(!g_layout.AddItem(1001))
      return INIT_FAILED;

   if(!g_layout.SetItemPreferredSize(
         1001,
         NOAT_LAYOUT_SIZE_MODE_FILL,0,
         NOAT_LAYOUT_SIZE_MODE_FIXED,24))
      return INIT_FAILED;

   if(!g_layout.SetItemMinSize(1001,60,20))
      return INIT_FAILED;

   if(!g_layout.Update())
      return INIT_FAILED;

   SNOAT_LayoutItem item;
   if(!g_layout.GetItem(1001,item))
      return INIT_FAILED;

   if(item.assigned_rect.height!=24)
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
