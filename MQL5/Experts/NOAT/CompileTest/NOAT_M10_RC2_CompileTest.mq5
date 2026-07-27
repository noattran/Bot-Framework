#property strict
#property version "1.02"

#include "../../../Include/NOAT/Presentation/M10RC2/NOAT_M10RC2_Runtime.mqh"

CNOAT_M10RC2_DashboardBuilder g_builder;
CNOAT_M10RC2_AutoLayout g_layout;
CNOAT_M10RC2_RenderModel g_model;
CNOAT_M10RC2_Runtime g_runtime;

int OnInit()
  {
   g_builder.Begin()
            .Title("title","COMPILE TEST","M10 RC2")
            .Metric("metric","VALUE","123")
            .Status("status","STATUS","PASS","Contract OK",NOAT_M10RC2_TONE_POSITIVE)
            .Progress("progress","PROGRESS","75%",75.0,NOAT_M10RC2_TONE_ACCENT);

   Print("NOAT M10 RC2 COMPILE TEST PASS. Components=",g_builder.Count());
   return INIT_SUCCEEDED;
  }

void OnDeinit(const int reason) {}
void OnTick() {}
