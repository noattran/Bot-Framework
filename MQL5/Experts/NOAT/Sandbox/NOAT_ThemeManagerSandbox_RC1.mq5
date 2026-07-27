#property strict
#property version "1.00"
#include "../../../Include/NOAT/Presentation/Dashboard/Theme/NOAT_ThemeManager.mqh"

CNOAT_ThemeManager g_manager;

int OnInit()
{
   if(!g_manager.Initialize(NOAT_THEME_DARK))
      return INIT_FAILED;

   SNOAT_LabelRenderModel label;
   NOAT_ResetLabelRenderModel(label);
   label.text="NOAT THEME MANAGER";
   label.text_style.bold=true;

   if(!g_manager.Apply(label))
      return INIT_FAILED;

   PrintFormat(
      "M08-005-004 THEME MANAGER SANDBOX ONLINE active=%s revision=%I64u label_font=%s/%d color=%u",
      g_manager.ActiveThemeName(),
      g_manager.Revision(),
      label.text_style.font_name,
      label.text_style.font_size,
      label.text_style.foreground
   );

   if(!g_manager.SetTheme(NOAT_THEME_LIGHT))
      return INIT_FAILED;

   if(!g_manager.Apply(label))
      return INIT_FAILED;

   PrintFormat(
      "M08-005-004 THEME SWITCH PASS active=%s revision=%I64u color=%u",
      g_manager.ActiveThemeName(),
      g_manager.Revision(),
      label.text_style.foreground
   );

   return INIT_SUCCEEDED;
}

void OnTick(){}
void OnDeinit(const int reason){ g_manager.Shutdown(); }
