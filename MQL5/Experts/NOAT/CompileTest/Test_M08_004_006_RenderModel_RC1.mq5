#property strict
#property version "1.00"
#property description "NOAT M08-004-006 RenderModel compile test"

#include "../../../Include/NOAT/Presentation/Dashboard/RenderModel/NOAT_RenderModelBuilder.mqh"

CNOAT_RenderModelBuilder g_builder;

CNOAT_LabelWidget g_label;
CNOAT_ValueWidget g_value;
CNOAT_StatusWidget g_status;
CNOAT_ProgressWidget g_progress;

int OnInit()
{
   if(!g_builder.Initialize())
      return INIT_FAILED;

   if(!g_label.Initialize("TITLE","NOAT Framework"))
      return INIT_FAILED;

   if(!g_value.Initialize("PNL","PNL"))
      return INIT_FAILED;

   if(!g_status.Initialize("DECISION","Entry allowed"))
      return INIT_FAILED;

   if(!g_progress.Initialize("RISK_LOAD"))
      return INIT_FAILED;

   g_label.SetRect(20,20,250,28);
   g_value.SetRect(20,55,250,26);
   g_status.SetRect(20,88,250,30);
   g_progress.SetRect(20,125,250,30);

   g_value.SetUnit("USD");
   g_value.SetValue(25.5);

   g_status.SetStatus(NOAT_STATUS_PASS);

   g_progress.SetRange(0,100);
   g_progress.SetValue(65);

   SNOAT_LabelRenderModel label_model;
   SNOAT_ValueRenderModel value_model;
   SNOAT_StatusRenderModel status_model;
   SNOAT_ProgressRenderModel progress_model;

   if(!g_builder.Build(g_label,label_model))
      return INIT_FAILED;

   if(!g_builder.Build(g_value,value_model))
      return INIT_FAILED;

   if(!g_builder.Build(g_status,status_model))
      return INIT_FAILED;

   if(!g_builder.Build(g_progress,progress_model))
      return INIT_FAILED;

   if(value_model.value_text!="$25.50")
      return INIT_FAILED;

   if(status_model.status_text!="PASS")
      return INIT_FAILED;

   if(progress_model.fill_rect.width<=0)
      return INIT_FAILED;

   return INIT_SUCCEEDED;
}

void OnTick(){}

void OnDeinit(const int reason)
{
   g_label.Shutdown();
   g_value.Shutdown();
   g_status.Shutdown();
   g_progress.Shutdown();
   g_builder.Shutdown();
}
