#property strict
#property version "1.00"

#include "../../../Include/NOAT/Presentation/Dashboard/Binding/NOAT_WidgetLayoutBinding.mqh"
#include "../../../Include/NOAT/Presentation/Dashboard/Layout/NOAT_VerticalLayout.mqh"

CNOAT_VerticalLayout g_layout;
CNOAT_WidgetBase g_widget;
CNOAT_WidgetLayoutBinding g_binding;

int OnInit()
{
   if(!g_layout.Initialize("V")) return INIT_FAILED;
   if(!g_layout.AttachOwnerUid(4001)) return INIT_FAILED;
   if(!g_layout.SetBounds(10,10,200,100)) return INIT_FAILED;
   if(!g_layout.AddItem(5001)) return INIT_FAILED;
   if(!g_layout.SetItemPreferredSize(5001,NOAT_LAYOUT_SIZE_MODE_FILL,0,NOAT_LAYOUT_SIZE_MODE_FIXED,24)) return INIT_FAILED;
   if(!g_layout.Update()) return INIT_FAILED;

   if(!g_widget.Initialize("W",NOAT_WIDGET_TYPE_CUSTOM)) return INIT_FAILED;
   if(!g_widget.AttachOwnerUid(4001)) return INIT_FAILED;

   if(!g_binding.Initialize(5001,4001)) return INIT_FAILED;
   if(!g_binding.Apply(g_layout,g_widget)) return INIT_FAILED;
   return INIT_SUCCEEDED;
}
void OnDeinit(const int reason){ g_binding.Shutdown(); g_widget.Shutdown(); g_layout.Shutdown(); }
void OnTick(){}
