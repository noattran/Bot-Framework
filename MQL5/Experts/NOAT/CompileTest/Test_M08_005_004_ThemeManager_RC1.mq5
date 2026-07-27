#property strict
#property version "1.00"
#include "../../../Include/NOAT/Presentation/Dashboard/Theme/NOAT_ThemeManager.mqh"

CNOAT_ThemeManager g_manager;

int OnInit()
{
   if(!g_manager.Initialize(NOAT_THEME_DARK)) return INIT_FAILED;
   if(g_manager.ActiveThemeId()!=NOAT_THEME_DARK) return INIT_FAILED;
   if(!g_manager.SetTheme(NOAT_THEME_LIGHT)) return INIT_FAILED;
   if(g_manager.ActiveThemeId()!=NOAT_THEME_LIGHT) return INIT_FAILED;
   return INIT_SUCCEEDED;
}

void OnTick(){}
void OnDeinit(const int reason){ g_manager.Shutdown(); }
