#property strict
#property version "1.00"
#include "../../../Include/NOAT/Presentation/Dashboard/Integration/NOAT_DashboardComposer.mqh"
CNOAT_DashboardComposer c;
int OnInit(){if(!c.Initialize("NOAT"))return INIT_FAILED;if(!c.AddPage(1,"OVERVIEW"))return INIT_FAILED;if(!c.AddSection(10,1,"MARKET",100))return INIT_FAILED;if(!c.AddWidget(1000,10,"SPREAD",2))return INIT_FAILED;return INIT_SUCCEEDED;}
void OnTick(){} void OnDeinit(const int r){c.Shutdown();}
