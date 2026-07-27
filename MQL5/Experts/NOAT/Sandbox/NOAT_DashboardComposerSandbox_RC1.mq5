#property strict
#property version "1.00"
#include "../../../Include/NOAT/Presentation/Dashboard/Integration/NOAT_DashboardComposer.mqh"
CNOAT_DashboardComposer c;int step=0;
int OnInit(){if(!c.Initialize("NOAT_MAIN"))return INIT_FAILED;c.AddPage(1,"OVERVIEW");c.AddPage(2,"RISK");c.AddSection(10,1,"MARKET",100);c.AddSection(20,2,"RISK",200);c.AddWidget(1000,10,"SPREAD",2);c.AddWidget(2000,20,"RISK_LOAD",4);EventSetTimer(2);PrintFormat("M08-003-001 COMPOSER SANDBOX ONLINE pages=%d sections=%d widgets=%d revision=%I64u",c.PageCount(),c.SectionCount(),c.WidgetCount(),c.Revision());return INIT_SUCCEEDED;}
void OnTimer(){c.SetPageVisible(2,(step%2)==0);PrintFormat("M08-003-001 Composer updated revision=%I64u",c.Revision());step++;}void OnTick(){}void OnDeinit(const int r){EventKillTimer();c.Shutdown();}
