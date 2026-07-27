#property strict
#property version "1.00"

#include "../../../Include/NOAT/Presentation/Dashboard/Widgets/NOAT_ProgressWidget.mqh"
CNOAT_ProgressWidget g_progress;
int OnInit()
{
   if(!g_progress.Initialize("risk_load")) return INIT_FAILED;
   if(!g_progress.AttachOwnerUid(3001)) return INIT_FAILED;
   if(!g_progress.SetRange(0.0,200.0)) return INIT_FAILED;
   if(!g_progress.SetValue(50.0)) return INIT_FAILED;
   if(g_progress.DisplayText()!="25%") return INIT_FAILED;
   return INIT_SUCCEEDED;
}
void OnDeinit(const int reason){ g_progress.Shutdown(); }
void OnTick(){}
