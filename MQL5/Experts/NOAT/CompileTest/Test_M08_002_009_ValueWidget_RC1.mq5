#property strict
#property version "1.00"
#include "../../../Include/NOAT/Presentation/Dashboard/Widgets/NOAT_ValueWidget.mqh"

CNOAT_ValueWidget g_value;

int OnInit()
{
   if(!g_value.Initialize("spread_value","Spread")) return INIT_FAILED;
   if(!g_value.AttachOwnerUid(1001)) return INIT_FAILED;
   if(!g_value.SetRect(10,10,220,28)) return INIT_FAILED;
   if(!g_value.SetDecimals(1)) return INIT_FAILED;
   if(!g_value.SetUnit("pts")) return INIT_FAILED;
   if(!g_value.SetValue(12.5)) return INIT_FAILED;
   if(!g_value.Update()) return INIT_FAILED;
   if(g_value.DisplayText()!="12.5 pts") return INIT_FAILED;
   return INIT_SUCCEEDED;
}

void OnDeinit(const int reason) { g_value.Shutdown(); }
void OnTick() {}
