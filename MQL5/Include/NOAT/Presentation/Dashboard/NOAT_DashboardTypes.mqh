#ifndef __NOAT_DASHBOARD_TYPES_MQH__
#define __NOAT_DASHBOARD_TYPES_MQH__

#define NOAT_DASHBOARD_MAX_PAGES 12
#define NOAT_DASHBOARD_MAX_ROWS  24

struct NOAT_DashboardRow
  {
   string key;
   string label;
   string value;
   color  value_color;
   bool   visible;

   void Reset()
     {
      key="";
      label="";
      value="";
      value_color=clrWhite;
      visible=false;
     }
  };

struct NOAT_DashboardPage
  {
   string id;
   string title;
   bool   enabled;
   int    row_count;
   NOAT_DashboardRow rows[NOAT_DASHBOARD_MAX_ROWS];

   void Reset()
     {
      id="";
      title="";
      enabled=true;
      row_count=0;
      for(int i=0;i<NOAT_DASHBOARD_MAX_ROWS;i++) rows[i].Reset();
     }

   bool IsValid() const
     {
      return StringLen(id)>0 && StringLen(title)>0;
     }
  };

struct NOAT_DashboardState
  {
   bool   initialized;
   bool   visible;
   bool   dirty;
   int    page_count;
   int    current_page_index;
   string current_page_id;
   ulong  render_count;
   ulong  page_change_count;
   string last_error;

   void Reset()
     {
      initialized=false;
      visible=true;
      dirty=true;
      page_count=0;
      current_page_index=-1;
      current_page_id="";
      render_count=0;
      page_change_count=0;
      last_error="";
     }
  };

#endif
