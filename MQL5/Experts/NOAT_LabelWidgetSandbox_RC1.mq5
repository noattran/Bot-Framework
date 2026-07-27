#property strict
#property version "1.00"
#property description "NOAT M08-002-008 LabelWidget runtime sandbox"

#include "../../../Include/NOAT/Presentation/Dashboard/Widgets/NOAT_LabelWidget.mqh"

#define NOAT_LABEL_SANDBOX_COUNT       4
#define NOAT_LABEL_STRESS_ITERATIONS 1000

CNOAT_LabelWidget g_labels[NOAT_LABEL_SANDBOX_COUNT];
int               g_step=0;

bool Check(const bool condition,
           const string operation,
           const int index=-1)
{
   if(condition)
      return true;

   string error="";

   if(index>=0 && index<ArraySize(g_labels))
   {
      error=g_labels[index].LastLabelError();

      if(error=="")
         error=g_labels[index].LastError();
   }

   Print("M08-002-008 FAIL: ",operation,
         " | error=",error);

   return false;
}

bool InitLabel(const int index,
               const string id,
               const string text,
               const int owner_uid,
               const int font_size,
               const bool bold,
               const ENUM_NOAT_LABEL_TEXT_ALIGN alignment,
               const string color_token)
{
   if(!Check(g_labels[index].Initialize(id,text),
             "Initialize "+id,index))
      return false;

   if(!Check(g_labels[index].AttachOwnerUid(owner_uid),
             "Attach owner "+id,index))
      return false;

   if(!Check(g_labels[index].SetRect(
         10,10+(index*32),260,28),
         "Set rect "+id,index))
      return false;

   if(!Check(g_labels[index].SetFontSize(font_size),
             "Set font size "+id,index))
      return false;

   if(!Check(g_labels[index].SetBold(bold),
             "Set bold "+id,index))
      return false;

   if(!Check(g_labels[index].SetTextAlignment(alignment),
             "Set alignment "+id,index))
      return false;

   if(!Check(g_labels[index].SetColorToken(color_token),
             "Set color token "+id,index))
      return false;

   if(!Check(g_labels[index].Update(),
             "Initial update "+id,index))
      return false;

   PrintFormat("M08-002-008 Label ready: %s | text=%s | font=%s/%d | bold=%s | italic=%s | align=%d | token=%s | revision=%I64u",
               g_labels[index].Id(),
               g_labels[index].Text(),
               g_labels[index].FontName(),
               g_labels[index].FontSize(),
               g_labels[index].IsBold() ? "true" : "false",
               g_labels[index].IsItalic() ? "true" : "false",
               (int)g_labels[index].TextAlignment(),
               g_labels[index].ColorToken(),
               g_labels[index].Revision());

   return true;
}

bool RunContractChecks()
{
   CNOAT_LabelWidget probe;

   if(!probe.Initialize("PROBE",""))
   {
      Print("M08-002-008 FAIL: empty text was rejected");
      return false;
   }

   if(probe.SetFontName(""))
   {
      Print("M08-002-008 FAIL: empty font name accepted");
      return false;
   }

   if(probe.SetFontSize(0))
   {
      Print("M08-002-008 FAIL: zero font size accepted");
      return false;
   }

   if(probe.SetColorToken(""))
   {
      Print("M08-002-008 FAIL: empty color token accepted");
      return false;
   }

   if(probe.SetTextAlignment(
         (ENUM_NOAT_LABEL_TEXT_ALIGN)99))
   {
      Print("M08-002-008 FAIL: invalid alignment accepted");
      return false;
   }

   probe.Shutdown();
   return true;
}

bool RunDirtySemanticsChecks()
{
   const ulong revision_before_text=g_labels[0].Revision();

   if(!g_labels[0].SetText("NOAT FRAMEWORK ONLINE"))
      return false;

   if(g_labels[0].Revision()!=revision_before_text)
   {
      Print("M08-002-008 FAIL: text change increased revision");
      return false;
   }

   if(!g_labels[0].IsStateDirty())
   {
      Print("M08-002-008 FAIL: text change did not mark state dirty");
      return false;
   }

   if(!g_labels[0].Update())
      return false;

   const ulong revision_before_font=g_labels[0].Revision();

   if(!g_labels[0].SetFontSize(
         g_labels[0].FontSize()+1))
      return false;

   if(g_labels[0].Revision()!=revision_before_font+1)
   {
      Print("M08-002-008 FAIL: font change did not increase revision");
      return false;
   }

   if(!g_labels[0].IsLayoutDirty())
   {
      Print("M08-002-008 FAIL: font change did not mark layout dirty");
      return false;
   }

   if(!g_labels[0].Update())
      return false;

   PrintFormat("M08-002-008 DIRTY SEMANTICS PASS text_revision=%I64u font_revision=%I64u",
               revision_before_text,
               g_labels[0].Revision());

   return true;
}

bool RunStressTest()
{
   const ulong revision=g_labels[1].Revision();

   for(int i=0;i<NOAT_LABEL_STRESS_ITERATIONS;i++)
   {
      const string text=StringFormat("Spread: %d",i);

      if(!g_labels[1].SetText(text))
         return false;

      if(!g_labels[1].Update())
         return false;
   }

   if(g_labels[1].Revision()!=revision)
   {
      PrintFormat("M08-002-008 FAIL: text stress changed revision initial=%I64u final=%I64u",
                  revision,
                  g_labels[1].Revision());

      return false;
   }

   if(g_labels[1].Text()!="Spread: 999")
   {
      Print("M08-002-008 FAIL: final stress text mismatch");
      return false;
   }

   PrintFormat("M08-002-008 STRESS PASS iterations=%d revision=%I64u mutation=%s render=%s",
               NOAT_LABEL_STRESS_ITERATIONS,
               g_labels[1].Revision(),
               g_labels[1].LastLabelMutationText(),
               g_labels[1].LastRenderResultText());

   return true;
}

int OnInit()
{
   if(!InitLabel(0,
                 "TITLE",
                 "NOAT FRAMEWORK",
                 1001,
                 14,
                 true,
                 NOAT_LABEL_TEXT_ALIGN_CENTER,
                 "TEXT_ACCENT"))
      return INIT_FAILED;

   if(!InitLabel(1,
                 "SPREAD_LABEL",
                 "Spread: 0",
                 1001,
                 11,
                 false,
                 NOAT_LABEL_TEXT_ALIGN_LEFT,
                 "TEXT_PRIMARY"))
      return INIT_FAILED;

   if(!InitLabel(2,
                 "RISK_LABEL",
                 "Risk Status",
                 1002,
                 11,
                 true,
                 NOAT_LABEL_TEXT_ALIGN_LEFT,
                 "TEXT_WARNING"))
      return INIT_FAILED;

   if(!InitLabel(3,
                 "DEBUG_LABEL",
                 "Decision: WAIT",
                 1003,
                 10,
                 false,
                 NOAT_LABEL_TEXT_ALIGN_RIGHT,
                 "TEXT_MUTED"))
      return INIT_FAILED;

   if(!RunContractChecks())
      return INIT_FAILED;

   if(!RunDirtySemanticsChecks())
      return INIT_FAILED;

   if(!RunStressTest())
      return INIT_FAILED;

   EventSetTimer(2);

   PrintFormat("M08-002-008 LABEL WIDGET SANDBOX ONLINE labels=%d",
               ArraySize(g_labels));

   return INIT_SUCCEEDED;
}

void OnTimer()
{
   const int index=g_step%ArraySize(g_labels);

   const string next_text=StringFormat(
      "%s #%d",
      g_labels[index].Id(),
      g_step
   );

   Check(g_labels[index].SetText(next_text),
         "Set timer text",index);

   if((g_step%3)==0)
   {
      Check(g_labels[index].SetColorToken(
            (g_step%2)==0 ? "TEXT_SUCCESS"
                          : "TEXT_WARNING"),
            "Set timer color token",index);
   }

   if((g_step%5)==0)
   {
      Check(g_labels[index].SetBold(
            !g_labels[index].IsBold()),
            "Toggle bold",index);
   }

   Check(g_labels[index].Update(),
         "Timer update",index);

   PrintFormat("M08-002-008 Label updated: %s | text=%s | bold=%s | token=%s | revision=%I64u | label_mutation=%s | widget_mutation=%s | render=%s",
               g_labels[index].Id(),
               g_labels[index].Text(),
               g_labels[index].IsBold() ? "true" : "false",
               g_labels[index].ColorToken(),
               g_labels[index].Revision(),
               g_labels[index].LastLabelMutationText(),
               g_labels[index].LastMutationReasonText(),
               g_labels[index].LastRenderResultText());

   g_step++;
}

void OnTick()
{
   for(int i=0;i<ArraySize(g_labels);i++)
      g_labels[i].Update();
}

void OnDeinit(const int reason)
{
   EventKillTimer();

   for(int i=0;i<ArraySize(g_labels);i++)
   {
      PrintFormat("M08-002-008 Label shutdown: %s | revision=%I64u",
                  g_labels[i].Id(),
                  g_labels[i].Revision());

      g_labels[i].Shutdown();
   }

   PrintFormat("M08-002-008 LABEL WIDGET SANDBOX OFFLINE reason=%d",
               reason);
}
