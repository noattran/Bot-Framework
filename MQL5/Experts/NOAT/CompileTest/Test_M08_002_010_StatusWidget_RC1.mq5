#property strict
#property version "1.00"

#include "../../../Include/NOAT/Presentation/Dashboard/Widgets/NOAT_StatusWidget.mqh"
CNOAT_StatusWidget g_status;
int OnInit()
{
   if(!g_status.Initialize("decision_status","Waiting for confirmation")) return INIT_FAILED;
   if(!g_status.AttachOwnerUid(1001)) return INIT_FAILED;
   if(!g_status.SetStatus(NOAT_STATUS_WAIT)) return INIT_FAILED;
   if(!g_status.SetSeverity(NOAT_STATUS_SEVERITY_INFO)) return INIT_FAILED;
   if(!g_status.SetForegroundToken("text_warning")) return INIT_FAILED;
   if(!g_status.SetBackgroundToken("bg_warning")) return INIT_FAILED;
   if(!g_status.SetIconToken("icon_wait")) return INIT_FAILED;
   if(!g_status.SetIconSize(14)) return INIT_FAILED;
   if(!g_status.Update()) return INIT_FAILED;
   return INIT_SUCCEEDED;
}
void OnDeinit(const int reason){ g_status.Shutdown(); }
void OnTick(){}
