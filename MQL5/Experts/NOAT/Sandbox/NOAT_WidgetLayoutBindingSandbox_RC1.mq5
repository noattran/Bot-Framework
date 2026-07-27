#property strict
#property version "1.00"

#include "../../../Include/NOAT/Presentation/Dashboard/Binding/NOAT_WidgetLayoutBinding.mqh"
#include "../../../Include/NOAT/Presentation/Dashboard/Layout/NOAT_VerticalLayout.mqh"

CNOAT_VerticalLayout g_layout;
CNOAT_WidgetBase g_widgets[3];
CNOAT_WidgetLayoutBinding g_bindings[3];

int OnInit()
{
   if(!g_layout.Initialize("VERTICAL")) return INIT_FAILED;
   if(!g_layout.AttachOwnerUid(4001)) return INIT_FAILED;
   if(!g_layout.SetBounds(20,20,300,160)) return INIT_FAILED;
   if(!g_layout.SetPadding(8,8,8,8)) return INIT_FAILED;
   if(!g_layout.SetGap(4)) return INIT_FAILED;

   for(int i=0;i<3;i++)
   {
      int uid=5001+i;
      if(!g_layout.AddItem(uid)) return INIT_FAILED;
      if(!g_layout.SetItemPreferredSize(uid,NOAT_LAYOUT_SIZE_MODE_FILL,0,NOAT_LAYOUT_SIZE_MODE_FIXED,28)) return INIT_FAILED;
      if(!g_widgets[i].Initialize(StringFormat("W%d",i),NOAT_WIDGET_TYPE_CUSTOM)) return INIT_FAILED;
      if(!g_widgets[i].AttachOwnerUid(4001)) return INIT_FAILED;
      if(!g_bindings[i].Initialize(uid,4001)) return INIT_FAILED;
   }

   if(!g_layout.Update()) return INIT_FAILED;

   for(int i=0;i<3;i++)
      if(!g_bindings[i].Apply(g_layout,g_widgets[i])) return INIT_FAILED;

   Print("M08-002-012 BINDING APPLY PASS");
   EventSetTimer(2);
   Print("M08-002-012 WIDGET-LAYOUT BINDING SANDBOX ONLINE");
   return INIT_SUCCEEDED;
}

void OnTimer()
{
   static int h=160;
   h=(h==160 ? 220 : 160);
   g_layout.SetBounds(20,20,300,h);
   g_layout.Update();

   for(int i=0;i<3;i++)
   {
      g_bindings[i].Apply(g_layout,g_widgets[i]);
      PrintFormat("M08-002-012 Bound widget: %s rect=%d,%d,%d,%d layout_revision=%I64u",
                  g_widgets[i].Id(),g_widgets[i].X(),g_widgets[i].Y(),
                  g_widgets[i].Width(),g_widgets[i].Height(),
                  g_bindings[i].LastLayoutRevision());
   }
}
void OnTick(){}
void OnDeinit(const int reason)
{
   EventKillTimer();
   for(int i=0;i<3;i++){ g_bindings[i].Shutdown(); g_widgets[i].Shutdown(); }
   g_layout.Shutdown();
}
