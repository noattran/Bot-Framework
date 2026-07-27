#property strict
#property version "1.00"
#property description "NOAT M08-002-004 WidgetBase RC2 compile test"

#include "../../../Include/NOAT/Presentation/Dashboard/Widgets/NOAT_WidgetBase.mqh"

CNOAT_WidgetBase g_widget;

int OnInit()
{
   if(!g_widget.Initialize("symbol_value",NOAT_WIDGET_TYPE_VALUE))
      return INIT_FAILED;

   if(!g_widget.AttachOwnerUid(10))
      return INIT_FAILED;

   if(!g_widget.SetRect(10,20,180,24))
      return INIT_FAILED;

   if(!g_widget.SetMargin(2,2,2,2))
      return INIT_FAILED;

   if(!g_widget.SetPadding(4,2,4,2))
      return INIT_FAILED;

   if(!g_widget.Update())
      return INIT_FAILED;

   if(g_widget.LastMutationReason()!=NOAT_WIDGET_MUTATION_PADDING)
      return INIT_FAILED;

   if(g_widget.LastRenderResult()!=NOAT_WIDGET_RENDER_SUCCESS)
      return INIT_FAILED;

   const ulong revision=g_widget.Revision();

   if(!g_widget.MarkStateDirty())
      return INIT_FAILED;

   if(!g_widget.Update())
      return INIT_FAILED;

   if(g_widget.Revision()!=revision)
      return INIT_FAILED;

   if(g_widget.LastMutationReason()!=NOAT_WIDGET_MUTATION_STATE_DIRTY)
      return INIT_FAILED;

   if(g_widget.LastRenderResult()!=NOAT_WIDGET_RENDER_SUCCESS)
      return INIT_FAILED;

   return INIT_SUCCEEDED;
}

void OnDeinit(const int reason)
{
   g_widget.Shutdown();
}

void OnTick()
{
}
