#property strict
#property version "1.00"
#include "../../../Include/NOAT/Presentation/Dashboard/Theme/NOAT_LightTheme.mqh"

CNOAT_LightTheme g_theme;

int OnInit()
{
   if(!g_theme.Initialize()) return INIT_FAILED;
   if(g_theme.ThemeId()!=NOAT_THEME_LIGHT) return INIT_FAILED;
   if(g_theme.Name()!="NOAT LIGHT") return INIT_FAILED;
   return INIT_SUCCEEDED;
}

void OnTick(){}
void OnDeinit(const int reason){ g_theme.Shutdown(); }
