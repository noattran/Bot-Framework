#property strict
#property version "1.00"

#include "../../../Include/NOAT/Presentation/Dashboard/Theme/NOAT_ThemeManager.mqh"
#include "../../../Include/NOAT/Presentation/Dashboard/Renderer/NOAT_ObjectManager.mqh"

CNOAT_ThemeManager g_theme;
CNOAT_ObjectManager g_objects;

int g_step=0;

bool DrawThemeCard(void)
{
   CNOAT_ThemeBase *theme=g_theme.ActiveTheme();

   if(theme==NULL)
      return false;

   g_objects.BeginBatch();

   if(!g_objects.SetRectangle(
         g_objects.BuildName("CARD","PANEL"),
         20,20,360,190,
         theme.Color(NOAT_COLOR_PANEL),
         theme.Color(NOAT_COLOR_BORDER_SOFT)))
      return false;

   SNOAT_ThemeFont title=theme.Font(NOAT_FONT_TITLE);
   SNOAT_ThemeFont body=theme.Font(NOAT_FONT_BODY);

   if(!g_objects.SetLabel(
         g_objects.BuildName("TITLE","TEXT"),
         36,42,
         g_theme.ActiveThemeName(),
         title.family,
         title.size,
         theme.Color(NOAT_COLOR_TEXT_ACCENT)))
      return false;

   if(!g_objects.SetLabel(
         g_objects.BuildName("VALUE","LABEL"),
         36,78,
         "PNL",
         body.family,
         body.size,
         theme.Color(NOAT_COLOR_TEXT_MUTED)))
      return false;

   if(!g_objects.SetLabel(
         g_objects.BuildName("VALUE","VALUE"),
         360,78,
         "$125.50",
         body.family,
         body.size,
         theme.Color(NOAT_COLOR_TEXT_SUCCESS),
         ANCHOR_RIGHT))
      return false;

   if(!g_objects.SetRectangle(
         g_objects.BuildName("STATUS","BG"),
         36,105,320,24,
         theme.Color(NOAT_COLOR_STATUS_PASS),
         theme.Color(NOAT_COLOR_BORDER_SOFT)))
      return false;

   if(!g_objects.SetLabel(
         g_objects.BuildName("STATUS","TEXT"),
         196,117,
         "PASS  Entry allowed",
         body.family,
         body.size,
         theme.Color(NOAT_COLOR_TEXT_PRIMARY),
         ANCHOR_CENTER))
      return false;

   if(!g_objects.SetRectangle(
         g_objects.BuildName("PROGRESS","TRACK"),
         36,148,320,12,
         theme.Color(NOAT_COLOR_PROGRESS_TRACK),
         theme.Color(NOAT_COLOR_BORDER_SOFT)))
      return false;

   if(!g_objects.SetRectangle(
         g_objects.BuildName("PROGRESS","FILL"),
         36,148,224,12,
         theme.Color(NOAT_COLOR_PROGRESS_MEDIUM),
         theme.Color(NOAT_COLOR_PROGRESS_MEDIUM)))
      return false;

   if(!g_objects.SetLabel(
         g_objects.BuildName("PROGRESS","TEXT"),
         356,166,
         "70%",
         body.family,
         theme.Size(NOAT_SIZE_TEXT_SMALL),
         theme.Color(NOAT_COLOR_TEXT_PRIMARY),
         ANCHOR_RIGHT_UPPER))
      return false;

   return g_objects.EndBatch();
}

int OnInit()
{
   if(!g_theme.Initialize(NOAT_THEME_DARK))
      return INIT_FAILED;

   if(!g_objects.Initialize(ChartID(),"NOAT_THEME"))
      return INIT_FAILED;

   if(!DrawThemeCard())
      return INIT_FAILED;

   EventSetTimer(3);

   PrintFormat(
      "M08-005-005 THEME SWITCHING SANDBOX ONLINE active=%s create=%I64u set=%I64u skip=%I64u redraw=%I64u",
      g_theme.ActiveThemeName(),
      g_objects.CreateCalls(),
      g_objects.SetCalls(),
      g_objects.SkipCalls(),
      g_objects.RedrawCalls()
   );

   return INIT_SUCCEEDED;
}

void OnTimer()
{
   const ENUM_NOAT_THEME_ID next=
      (g_theme.ActiveThemeId()==NOAT_THEME_DARK
       ? NOAT_THEME_LIGHT
       : NOAT_THEME_DARK);

   const ulong create_before=g_objects.CreateCalls();

   if(!g_theme.SetTheme(next))
      return;

   if(!DrawThemeCard())
      return;

   const bool recreated=
      (g_objects.CreateCalls()!=create_before);

   PrintFormat(
      "M08-005-005 Theme switched: active=%s theme_revision=%I64u create=%I64u set=%I64u skip=%I64u redraw=%I64u recreated=%s",
      g_theme.ActiveThemeName(),
      g_theme.Revision(),
      g_objects.CreateCalls(),
      g_objects.SetCalls(),
      g_objects.SkipCalls(),
      g_objects.RedrawCalls(),
      recreated ? "true" : "false"
   );

   g_step++;
}

void OnTick(){}

void OnDeinit(const int reason)
{
   EventKillTimer();
   g_objects.Shutdown();
   g_theme.Shutdown();

   PrintFormat(
      "M08-005-005 THEME SWITCHING SANDBOX OFFLINE reason=%d",
      reason
   );
}
