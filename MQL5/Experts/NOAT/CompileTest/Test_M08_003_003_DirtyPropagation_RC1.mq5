#property strict
#property version "1.00"
#include "../../../Include/NOAT/Presentation/Dashboard/Integration/NOAT_DirtyPropagation.mqh"
CNOAT_DirtyPropagation d;
int OnInit(){if(!d.Initialize())return INIT_FAILED;if(!d.AddNode(1))return INIT_FAILED;if(!d.AddNode(10,1))return INIT_FAILED;if(!d.AddNode(100,10))return INIT_FAILED;if(!d.MarkDirty(100,NOAT_DIRTY_LEVEL_STATE))return INIT_FAILED;if(d.Level(1)!=NOAT_DIRTY_LEVEL_STATE)return INIT_FAILED;return INIT_SUCCEEDED;}
void OnTick(){}void OnDeinit(const int r){d.Shutdown();}
