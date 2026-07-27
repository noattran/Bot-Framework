#property strict
#property version "1.00"
#include "../../../Include/NOAT/Presentation/Dashboard/Theme/NOAT_ThemeBase.mqh"

CNOAT_ThemeBase g_theme;

int OnInit()
{
   if(!g_theme.Initialize()) return INIT_FAILED;

   g_theme.SetColor(NOAT_COLOR_CANVAS,C'20,24,30');
   g_theme.SetColor(NOAT_COLOR_TEXT_PRIMARY,clrWhite);
   g_theme.SetFont(NOAT_FONT_TITLE,"Arial",14,true,false);
   g_theme.SetSpace(NOAT_SPACE_XS,2);
   g_theme.SetSpace(NOAT_SPACE_SM,4);
   g_theme.SetSpace(NOAT_SPACE_MD,8);
   g_theme.SetSpace(NOAT_SPACE_LG,12);
   g_theme.SetSpace(NOAT_SPACE_XL,16);

   SNOAT_ThemeFont title=g_theme.Font(NOAT_FONT_TITLE);

   PrintFormat(
      "M08-005-001 THEME BASE SANDBOX ONLINE revision=%I64u canvas=%u title=%s/%d bold=%s spacing=%d/%d/%d/%d/%d",
      g_theme.Revision(),
      g_theme.Color(NOAT_COLOR_CANVAS),
      title.family,
      title.size,
      title.bold ? "true" : "false",
      g_theme.Space(NOAT_SPACE_XS),
      g_theme.Space(NOAT_SPACE_SM),
      g_theme.Space(NOAT_SPACE_MD),
      g_theme.Space(NOAT_SPACE_LG),
      g_theme.Space(NOAT_SPACE_XL)
   );

   return INIT_SUCCEEDED;
}

void OnTick(){}
void OnDeinit(const int reason){ g_theme.Shutdown(); }
