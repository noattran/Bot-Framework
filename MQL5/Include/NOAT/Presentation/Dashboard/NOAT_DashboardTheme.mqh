#ifndef __NOAT_DASHBOARD_THEME_MQH__
#define __NOAT_DASHBOARD_THEME_MQH__

struct NOAT_DashboardTheme
  {
   color background_color;
   color border_color;
   color header_color;
   color title_color;
   color label_color;
   color value_color;
   color muted_color;
   color active_tab_color;
   color inactive_tab_color;
   color active_tab_text_color;
   color inactive_tab_text_color;
   string font_name;
   int title_font_size;
   int tab_font_size;
   int row_font_size;

   void SetDefault()
     {
      background_color=C'18,23,31';
      border_color=C'78,96,120';
      header_color=C'28,37,49';
      title_color=C'255,215,64';
      label_color=C'190,205,220';
      value_color=clrWhite;
      muted_color=C'130,145,160';
      active_tab_color=C'42,108,155';
      inactive_tab_color=C'38,48,61';
      active_tab_text_color=clrWhite;
      inactive_tab_text_color=C'175,188,202';
      font_name="Arial";
      title_font_size=12;
      tab_font_size=10;
      row_font_size=11;
     }
  };

#endif
