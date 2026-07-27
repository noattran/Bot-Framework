#property strict
#property version "1.00"
#include "../../../Include/NOAT/Presentation/Dashboard/Theme/NOAT_LightTheme.mqh"

CNOAT_LightTheme g_theme;

int OnInit()
{
   if(!g_theme.Initialize()) return INIT_FAILED;

   PrintFormat(
      "M08-005-002 LIGHT THEME SANDBOX ONLINE name=%s revision=%I64u canvas=%u panel=%u text=%u accent=%u pass=%u danger=%u",
      g_theme.Name(),
      g_theme.Revision(),
      g_theme.Color(NOAT_COLOR_CANVAS),
      g_theme.Color(NOAT_COLOR_PANEL),
      g_theme.Color(NOAT_COLOR_TEXT_PRIMARY),
      g_theme.Color(NOAT_COLOR_TEXT_ACCENT),
      g_theme.Color(NOAT_COLOR_STATUS_PASS),
      g_theme.Color(NOAT_COLOR_TEXT_DANGER)
   );

   return INIT_SUCCEEDED;
}

void OnTick(){}
void OnDeinit(const int reason){ g_theme.Shutdown(); }
