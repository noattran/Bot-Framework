#property strict
#property version "1.00"
#property description "NOAT M08-004-006 RenderModel runtime sandbox"

#include "../../../Include/NOAT/Presentation/Dashboard/RenderModel/NOAT_RenderModelBuilder.mqh"

#define NOAT_RENDER_MODEL_STRESS_ITERATIONS 1000

CNOAT_RenderModelBuilder g_builder;

CNOAT_LabelWidget g_label;
CNOAT_ValueWidget g_value;
CNOAT_StatusWidget g_status;
CNOAT_ProgressWidget g_progress;

int g_step=0;

bool InitializeWidgets()
{
   if(!g_label.Initialize(
         "TITLE",
         "NOAT DASHBOARD LONG TITLE FOR ELLIPSIS"))
      return false;

   if(!g_value.Initialize("PNL","PNL"))
      return false;

   if(!g_status.Initialize(
         "DECISION",
         "Waiting for confirmation"))
      return false;

   if(!g_progress.Initialize("RISK_LOAD"))
      return false;

   g_label.SetRect(20,20,220,28);
   g_label.SetFontSize(13);
   g_label.SetBold(true);
   g_label.SetColorToken("TEXT_ACCENT");

   g_value.SetRect(20,55,280,26);
   g_value.SetDecimals(2);
   g_value.SetUnit("USD");
   g_value.SetValue(25.50);
   g_value.SetColorToken("TEXT_SUCCESS");

   g_status.SetRect(20,88,300,30);
   g_status.SetStatus(NOAT_STATUS_WAIT);

   g_progress.SetRect(20,125,300,30);
   g_progress.SetRange(0,100);
   g_progress.SetValue(65);

   return true;
}

bool RunContractChecks()
{
   SNOAT_LabelRenderModel label_model;
   SNOAT_ValueRenderModel value_model;
   SNOAT_StatusRenderModel status_model;
   SNOAT_ProgressRenderModel progress_model;

   if(!g_builder.Build(g_label,label_model))
      return false;

   if(!g_builder.Build(g_value,value_model))
      return false;

   if(!g_builder.Build(g_status,status_model))
      return false;

   if(!g_builder.Build(g_progress,progress_model))
      return false;

   if(label_model.meta.model_type!=
      NOAT_RENDER_MODEL_LABEL)
      return false;

   if(value_model.value_text!="$25.50")
      return false;

   if(status_model.status_text!="WAIT")
      return false;

   if(progress_model.percent!=65.0)
      return false;

   PrintFormat(
      "M08-004-006 MODEL CONTRACT PASS label=%s clipped=%s value=%s status=%s progress=%s",
      label_model.text,
      label_model.clipped ? "true" : "false",
      value_model.value_text,
      status_model.status_text,
      progress_model.text
   );

   return true;
}

bool RunStressTest()
{
   const ulong label_revision=g_label.Revision();
   const ulong value_revision=g_value.Revision();
   const ulong status_revision=g_status.Revision();
   const ulong progress_revision=g_progress.Revision();

   SNOAT_LabelRenderModel label_model;
   SNOAT_ValueRenderModel value_model;
   SNOAT_StatusRenderModel status_model;
   SNOAT_ProgressRenderModel progress_model;

   for(int i=0;i<NOAT_RENDER_MODEL_STRESS_ITERATIONS;i++)
   {
      g_value.SetValue((double)i/10.0);
      g_status.SetStatus(
         (ENUM_NOAT_STATUS_CODE)(i%7)
      );
      g_progress.SetValue((double)(i%101));

      if(!g_builder.Build(g_label,label_model))
         return false;

      if(!g_builder.Build(g_value,value_model))
         return false;

      if(!g_builder.Build(g_status,status_model))
         return false;

      if(!g_builder.Build(g_progress,progress_model))
         return false;
   }

   if(g_label.Revision()!=label_revision)
      return false;

   if(g_value.Revision()!=value_revision)
      return false;

   if(g_status.Revision()!=status_revision)
      return false;

   if(g_progress.Revision()!=progress_revision)
      return false;

   PrintFormat(
      "M08-004-006 STRESS PASS iterations=%d builds=%I64u failed=%I64u widget_revisions=%I64u/%I64u/%I64u/%I64u",
      NOAT_RENDER_MODEL_STRESS_ITERATIONS,
      g_builder.BuildCount(),
      g_builder.FailedCount(),
      g_label.Revision(),
      g_value.Revision(),
      g_status.Revision(),
      g_progress.Revision()
   );

   return true;
}

int OnInit()
{
   if(!g_builder.Initialize())
      return INIT_FAILED;

   if(!InitializeWidgets())
      return INIT_FAILED;

   if(!RunContractChecks())
      return INIT_FAILED;

   if(!RunStressTest())
      return INIT_FAILED;

   EventSetTimer(2);

   Print(
      "M08-004-006 RENDER MODEL SANDBOX ONLINE"
   );

   return INIT_SUCCEEDED;
}

void OnTimer()
{
   g_value.SetValue(
      ((double)(g_step-5))*2.50
   );

   g_status.SetStatus(
      (ENUM_NOAT_STATUS_CODE)(g_step%7)
   );

   g_status.SetMessage(
      StringFormat("Reason #%d",g_step)
   );

   g_progress.SetValue(
      (double)((g_step*11)%101)
   );

   SNOAT_LabelRenderModel label_model;
   SNOAT_ValueRenderModel value_model;
   SNOAT_StatusRenderModel status_model;
   SNOAT_ProgressRenderModel progress_model;

   g_builder.Build(g_label,label_model);
   g_builder.Build(g_value,value_model);
   g_builder.Build(g_status,status_model);
   g_builder.Build(g_progress,progress_model);

   PrintFormat(
      "M08-004-006 Models built: label=%s | value=%s | status=%s/%s | progress=%s fill=%d | builds=%I64u",
      label_model.text,
      value_model.value_text,
      status_model.icon_text,
      status_model.status_text,
      progress_model.text,
      progress_model.fill_rect.width,
      g_builder.BuildCount()
   );

   g_step++;
}

void OnTick(){}

void OnDeinit(const int reason)
{
   EventKillTimer();

   g_label.Shutdown();
   g_value.Shutdown();
   g_status.Shutdown();
   g_progress.Shutdown();
   g_builder.Shutdown();

   PrintFormat(
      "M08-004-006 RENDER MODEL SANDBOX OFFLINE reason=%d",
      reason
   );
}
