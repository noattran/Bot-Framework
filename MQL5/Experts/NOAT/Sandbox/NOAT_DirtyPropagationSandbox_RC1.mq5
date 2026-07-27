#property strict
#property version "1.00"
#include "../../../Include/NOAT/Presentation/Dashboard/Integration/NOAT_DirtyPropagation.mqh"
CNOAT_DirtyPropagation d;
int OnInit(){d.Initialize();d.AddNode(1);d.AddNode(10,1);d.AddNode(100,10);d.AddNode(1000,100);d.MarkDirty(1000,NOAT_DIRTY_LEVEL_LAYOUT);if(d.Level(1)!=NOAT_DIRTY_LEVEL_LAYOUT)return INIT_FAILED;Print("M08-003-003 DIRTY PROPAGATION PASS");Print("M08-003-003 DIRTY PROPAGATION SANDBOX ONLINE");return INIT_SUCCEEDED;}
void OnTick(){}void OnDeinit(const int r){d.Shutdown();}
