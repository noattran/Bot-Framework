#property strict
#property version "1.00"
#property description "NOAT M08-002-008 LabelWidget compile test"

#include "../../../Include/NOAT/Presentation/Dashboard/Widgets/NOAT_LabelWidget.mqh"

CNOAT_LabelWidget g_label;

int OnInit()
{
   if(!g_label.Initialize("dashboard_title","NOAT Framework"))
      return INIT_FAILED;

   if(!g_label.AttachOwnerUid(1001))
      return INIT_FAILED;

   if(!g_label.SetRect(10,10,240,28))
      return INIT_FAILED;

   if(!g_label.SetFontName("Arial"))
      return INIT_FAILED;

   if(!g_label.SetFontSize(14))
      return INIT_FAILED;

   if(!g_label.SetBold(true))
      return INIT_FAILED;

   if(!g_label.SetTextAlignment(NOAT_LABEL_TEXT_ALIGN_CENTER))
      return INIT_FAILED;

   if(!g_label.SetColorToken("text_accent"))
      return INIT_FAILED;

   if(!g_label.Update())
      return INIT_FAILED;

   if(g_label.Type()!=NOAT_WIDGET_TYPE_LABEL)
      return INIT_FAILED;

   if(g_label.ColorToken()!="TEXT_ACCENT")
      return INIT_FAILED;

   return INIT_SUCCEEDED;
}

void OnDeinit(const int reason)
{
   g_label.Shutdown();
}

void OnTick()
{
}
