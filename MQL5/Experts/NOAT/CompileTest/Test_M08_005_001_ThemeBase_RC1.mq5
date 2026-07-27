#property strict
#property version "1.00"
#include "../../../Include/NOAT/Presentation/Dashboard/Theme/NOAT_ThemeBase.mqh"

CNOAT_ThemeBase g_theme;

int OnInit()
{
   if(!g_theme.Initialize()) return INIT_FAILED;
   if(!g_theme.SetColor(NOAT_COLOR_TEXT_PRIMARY,clrWhite)) return INIT_FAILED;
   if(!g_theme.SetFont(NOAT_FONT_BODY,"Arial",10,false,false)) return INIT_FAILED;
   if(!g_theme.SetSpace(NOAT_SPACE_MD,8)) return INIT_FAILED;
   if(g_theme.Space(NOAT_SPACE_MD)!=8) return INIT_FAILED;
   return INIT_SUCCEEDED;
}

void OnTick(){}
void OnDeinit(const int reason){ g_theme.Shutdown(); }
