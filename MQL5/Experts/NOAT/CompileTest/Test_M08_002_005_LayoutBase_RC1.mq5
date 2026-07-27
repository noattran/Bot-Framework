#property strict
#property version "1.00"
#property description "NOAT M08-002-005 LayoutBase compile test"

#include "../../../Include/NOAT/Presentation/Dashboard/Layout/NOAT_LayoutBase.mqh"

CNOAT_LayoutBase g_layout;

int OnInit()
{
   if(!g_layout.Initialize("overview_stack",NOAT_LAYOUT_TYPE_BASE))
      return INIT_FAILED;

   if(!g_layout.AttachOwnerUid(100))
      return INIT_FAILED;

   if(!g_layout.SetBounds(10,10,320,240))
      return INIT_FAILED;

   if(!g_layout.SetPadding(8,8,8,8))
      return INIT_FAILED;

   if(!g_layout.SetGap(4))
      return INIT_FAILED;

   if(!g_layout.AddItem(1001))
      return INIT_FAILED;

   if(!g_layout.SetItemPreferredSize(1001,NOAT_LAYOUT_SIZE_AUTO,24))
      return INIT_FAILED;

   if(!g_layout.SetItemMinSize(1001,40,20))
      return INIT_FAILED;

   if(!g_layout.SetItemWeight(1001,1.0))
      return INIT_FAILED;

   if(!g_layout.Update())
      return INIT_FAILED;

   if(g_layout.LastLayoutResult()!=NOAT_LAYOUT_RESULT_SUCCESS)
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
