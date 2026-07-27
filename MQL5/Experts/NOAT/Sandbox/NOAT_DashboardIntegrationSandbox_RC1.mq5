#property strict
#property version "1.00"
#include "../../../Include/NOAT/Presentation/Dashboard/Integration/NOAT_DashboardComposer.mqh"
#include "../../../Include/NOAT/Presentation/Dashboard/Integration/NOAT_DirtyPropagation.mqh"
#include "../../../Include/NOAT/Presentation/Dashboard/Integration/NOAT_RenderPipeline.mqh"
#include "../../../Include/NOAT/Presentation/Dashboard/Layout/NOAT_VerticalLayout.mqh"
#include "../../../Include/NOAT/Presentation/Dashboard/Binding/NOAT_WidgetLayoutBinding.mqh"
#include "../../../Include/NOAT/Presentation/Dashboard/Widgets/NOAT_LabelWidget.mqh"
#include "../../../Include/NOAT/Presentation/Dashboard/Widgets/NOAT_ValueWidget.mqh"
#include "../../../Include/NOAT/Presentation/Dashboard/Widgets/NOAT_StatusWidget.mqh"
#include "../../../Include/NOAT/Presentation/Dashboard/Widgets/NOAT_ProgressWidget.mqh"

CNOAT_DashboardComposer c;CNOAT_DirtyPropagation d;CNOAT_RendererBase r;CNOAT_RenderPipeline p;CNOAT_VerticalLayout l;
CNOAT_LabelWidget title;CNOAT_ValueWidget spread;CNOAT_StatusWidget trend;CNOAT_ProgressWidget risk;
CNOAT_WidgetLayoutBinding b0,b1,b2,b3;int step=0;

bool Item(int uid,int h){return l.AddItem(uid)&&l.SetItemPreferredSize(uid,NOAT_LAYOUT_SIZE_MODE_FILL,0,NOAT_LAYOUT_SIZE_MODE_FIXED,h)&&l.SetItemMinSize(uid,100,h);}
int OnInit(){
 if(!c.Initialize("NOAT_INT")||!c.AddPage(1,"OVERVIEW")||!c.AddSection(10,1,"MARKET",100))return INIT_FAILED;
 c.AddWidget(1000,10,"TITLE",1);c.AddWidget(1001,10,"SPREAD",2);c.AddWidget(1002,10,"TREND",3);c.AddWidget(1003,10,"RISK",4);
 d.Initialize();d.AddNode(1);d.AddNode(10,1);d.AddNode(1000,10);d.AddNode(1001,10);d.AddNode(1002,10);d.AddNode(1003,10);
 if(!l.Initialize("V")||!l.AttachOwnerUid(10)||!l.SetBounds(20,20,320,180)||!l.SetPadding(8,8,8,8)||!l.SetGap(4))return INIT_FAILED;
 if(!Item(1000,28)||!Item(1001,24)||!Item(1002,24)||!Item(1003,24))return INIT_FAILED;
 if(!title.Initialize("TITLE","NOAT FRAMEWORK")||!spread.Initialize("SPREAD","Spread")||!trend.Initialize("TREND","WAIT")||!risk.Initialize("RISK"))return INIT_FAILED;
 title.AttachOwnerUid(10);spread.AttachOwnerUid(10);trend.AttachOwnerUid(10);risk.AttachOwnerUid(10);
 b0.Initialize(1000,10);b1.Initialize(1001,10);b2.Initialize(1002,10);b3.Initialize(1003,10);
 if(!r.Initialize(ChartID(),"NOAT_INT")||!p.Initialize(r))return INIT_FAILED;
 p.AddWidget(1000,title);p.AddWidget(1001,spread);p.AddWidget(1002,trend);p.AddWidget(1003,risk);
 if(!l.Update()||!b0.Apply(l,title)||!b1.Apply(l,spread)||!b2.Apply(l,trend)||!b3.Apply(l,risk)||!p.Execute())return INIT_FAILED;
 PrintFormat("M08-003-004 INTEGRATION PASS pages=%d sections=%d widgets=%d rendered=%d",c.PageCount(),c.SectionCount(),c.WidgetCount(),p.RenderedCount());
 EventSetTimer(2);Print("M08-003-004 DASHBOARD INTEGRATION SANDBOX ONLINE");return INIT_SUCCEEDED;
}
void OnTimer(){spread.SetValue(step%30);spread.SetUnit("pts");trend.SetStatus((ENUM_NOAT_STATUS_CODE)(1+(step%3)));trend.SetMessage(trend.StatusText());risk.SetValue((step*7)%101);d.MarkDirty(1001,NOAT_DIRTY_LEVEL_STATE);spread.Update();trend.Update();risk.Update();p.Execute();PrintFormat("M08-003-004 Dashboard tick spread=%s trend=%s risk=%s rendered=%d dirty=%d",spread.DisplayText(),trend.StatusText(),risk.DisplayText(),p.RenderedCount(),(int)d.Level(1));d.ClearNode(1,true);step++;}
void OnTick(){}void OnDeinit(const int r0){EventKillTimer();b0.Shutdown();b1.Shutdown();b2.Shutdown();b3.Shutdown();title.Shutdown();spread.Shutdown();trend.Shutdown();risk.Shutdown();l.Shutdown();p.Shutdown();r.Shutdown();d.Shutdown();c.Shutdown();}
