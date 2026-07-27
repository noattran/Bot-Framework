#ifndef __NOAT_DASHBOARD_CORE_MQH__
#define __NOAT_DASHBOARD_CORE_MQH__

#include "NOAT_DashboardPageManager.mqh"
#include "NOAT_DashboardTheme.mqh"

class CNOAT_DashboardCore
  {
private:
   long                       m_chart_id;
   int                        m_subwindow;
   string                     m_prefix;
   string                     m_title;
   int                        m_x;
   int                        m_y;
   int                        m_width;
   int                        m_height;
   int                        m_row_height;
   NOAT_DashboardTheme        m_theme;
   CNOAT_DashboardPageManager m_pages;
   NOAT_DashboardState        m_state;

   string Name(const string suffix) const { return m_prefix+suffix; }

   bool EnsureRectangle(const string name,
                        const int x,
                        const int y,
                        const int width,
                        const int height,
                        const color background,
                        const color border)
     {
      if(ObjectFind(m_chart_id,name)<0)
        {
         if(!ObjectCreate(m_chart_id,name,OBJ_RECTANGLE_LABEL,m_subwindow,0,0)) return false;
         ObjectSetInteger(m_chart_id,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
         ObjectSetInteger(m_chart_id,name,OBJPROP_SELECTABLE,false);
         ObjectSetInteger(m_chart_id,name,OBJPROP_HIDDEN,true);
        }
      ObjectSetInteger(m_chart_id,name,OBJPROP_XDISTANCE,x);
      ObjectSetInteger(m_chart_id,name,OBJPROP_YDISTANCE,y);
      ObjectSetInteger(m_chart_id,name,OBJPROP_XSIZE,width);
      ObjectSetInteger(m_chart_id,name,OBJPROP_YSIZE,height);
      ObjectSetInteger(m_chart_id,name,OBJPROP_BGCOLOR,background);
      ObjectSetInteger(m_chart_id,name,OBJPROP_BORDER_COLOR,border);
      ObjectSetInteger(m_chart_id,name,OBJPROP_COLOR,border);
      return true;
     }

   bool EnsureLabel(const string name,
                    const string text,
                    const int x,
                    const int y,
                    const int font_size,
                    const color text_color,
                    const ENUM_ANCHOR_POINT anchor=ANCHOR_LEFT_UPPER)
     {
      if(ObjectFind(m_chart_id,name)<0)
        {
         if(!ObjectCreate(m_chart_id,name,OBJ_LABEL,m_subwindow,0,0)) return false;
         ObjectSetInteger(m_chart_id,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
         ObjectSetInteger(m_chart_id,name,OBJPROP_SELECTABLE,false);
         ObjectSetInteger(m_chart_id,name,OBJPROP_HIDDEN,true);
        }
      ObjectSetInteger(m_chart_id,name,OBJPROP_XDISTANCE,x);
      ObjectSetInteger(m_chart_id,name,OBJPROP_YDISTANCE,y);
      ObjectSetInteger(m_chart_id,name,OBJPROP_ANCHOR,anchor);
      ObjectSetInteger(m_chart_id,name,OBJPROP_FONTSIZE,font_size);
      ObjectSetInteger(m_chart_id,name,OBJPROP_COLOR,text_color);
      ObjectSetString(m_chart_id,name,OBJPROP_FONT,m_theme.font_name);
      ObjectSetString(m_chart_id,name,OBJPROP_TEXT,text);
      return true;
     }

   bool EnsureButton(const string name,
                     const string text,
                     const int x,
                     const int y,
                     const int width,
                     const int height,
                     const bool active)
     {
      if(ObjectFind(m_chart_id,name)<0)
        {
         if(!ObjectCreate(m_chart_id,name,OBJ_BUTTON,m_subwindow,0,0)) return false;
         ObjectSetInteger(m_chart_id,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
         ObjectSetInteger(m_chart_id,name,OBJPROP_HIDDEN,true);
        }
      ObjectSetInteger(m_chart_id,name,OBJPROP_XDISTANCE,x);
      ObjectSetInteger(m_chart_id,name,OBJPROP_YDISTANCE,y);
      ObjectSetInteger(m_chart_id,name,OBJPROP_XSIZE,width);
      ObjectSetInteger(m_chart_id,name,OBJPROP_YSIZE,height);
      ObjectSetInteger(m_chart_id,name,OBJPROP_FONTSIZE,m_theme.tab_font_size);
      ObjectSetInteger(m_chart_id,name,OBJPROP_BGCOLOR,active ? m_theme.active_tab_color : m_theme.inactive_tab_color);
      ObjectSetInteger(m_chart_id,name,OBJPROP_COLOR,active ? m_theme.active_tab_text_color : m_theme.inactive_tab_text_color);
      ObjectSetInteger(m_chart_id,name,OBJPROP_BORDER_COLOR,m_theme.border_color);
      ObjectSetString(m_chart_id,name,OBJPROP_FONT,m_theme.font_name);
      ObjectSetString(m_chart_id,name,OBJPROP_TEXT,text);
      ObjectSetInteger(m_chart_id,name,OBJPROP_STATE,false);
      return true;
     }

   void HideUnusedRows(const int first_unused)
     {
      for(int i=first_unused;i<NOAT_DASHBOARD_MAX_ROWS;i++)
        {
         const string label_name=Name("ROW_LABEL_"+(string)i);
         const string value_name=Name("ROW_VALUE_"+(string)i);
         if(ObjectFind(m_chart_id,label_name)>=0) ObjectSetString(m_chart_id,label_name,OBJPROP_TEXT,"");
         if(ObjectFind(m_chart_id,value_name)>=0) ObjectSetString(m_chart_id,value_name,OBJPROP_TEXT,"");
        }
     }

public:
   CNOAT_DashboardCore()
     {
      m_state.Reset();
      m_theme.SetDefault();
      m_chart_id=0;
      m_subwindow=0;
      m_prefix="NOAT_DASH_";
      m_title="NOAT FRAMEWORK";
      m_x=12;
      m_y=24;
      m_width=430;
      m_height=420;
      m_row_height=24;
     }

   bool Initialize(const long chart_id,
                   const string instance_id,
                   const string title,
                   string &error,
                   const int x=12,
                   const int y=24,
                   const int width=430,
                   const int height=420,
                   const int subwindow=0)
     {
      error="";
      if(m_state.initialized)
        { error="DASHBOARD_ALREADY_INITIALIZED"; return false; }
      if(StringLen(instance_id)<=0)
        { error="DASHBOARD_INSTANCE_ID_EMPTY"; return false; }
      if(width<320 || height<240)
        { error="DASHBOARD_SIZE_TOO_SMALL"; return false; }

      m_chart_id=chart_id;
      m_subwindow=subwindow;
      m_prefix="NOAT_DASH_"+instance_id+"_";
      m_title=title;
      m_x=x;
      m_y=y;
      m_width=width;
      m_height=height;
      m_pages.Reset();
      m_state.Reset();
      m_state.initialized=true;
      m_state.visible=true;
      m_state.dirty=true;
      return true;
     }

   void SetTheme(const NOAT_DashboardTheme &theme)
     {
      m_theme=theme;
      m_state.dirty=true;
     }

   bool RegisterPage(const string page_id,const string title,string &error)
     {
      if(!m_state.initialized)
        { error="DASHBOARD_NOT_INITIALIZED"; return false; }
      const bool ok=m_pages.RegisterPage(page_id,title,error);
      if(ok)
        {
         m_state.page_count=m_pages.PageCount();
         m_state.current_page_index=m_pages.CurrentIndex();
         m_state.current_page_id=m_pages.CurrentPageId();
         m_state.dirty=true;
        }
      else m_state.last_error=error;
      return ok;
     }

   bool SetCurrentPage(const string page_id,string &error)
     {
      const string previous=m_pages.CurrentPageId();
      const bool ok=m_pages.SetCurrentPage(page_id,error);
      if(ok)
        {
         m_state.current_page_index=m_pages.CurrentIndex();
         m_state.current_page_id=m_pages.CurrentPageId();
         if(previous!=m_state.current_page_id) m_state.page_change_count++;
         m_state.dirty=true;
        }
      else m_state.last_error=error;
      return ok;
     }

   bool UpsertRow(const string page_id,
                  const string row_key,
                  const string label,
                  const string value,
                  string &error,
                  const color value_color=clrWhite)
     {
      const bool ok=m_pages.UpsertRow(page_id,row_key,label,value,value_color,error);
      if(ok && page_id==m_pages.CurrentPageId()) m_state.dirty=true;
      if(!ok) m_state.last_error=error;
      return ok;
     }

   void SetVisible(const bool visible)
     {
      m_state.visible=visible;
      m_state.dirty=true;
     }

   bool Render(const bool force=false)
     {
      if(!m_state.initialized) return false;
      if(!force && !m_state.dirty) return true;

      if(!m_state.visible)
        {
         ObjectsDeleteAll(m_chart_id,m_prefix);
         ChartRedraw(m_chart_id);
         m_state.dirty=false;
         return true;
        }

      bool ok=true;
      ok=EnsureRectangle(Name("BACKGROUND"),m_x,m_y,m_width,m_height,m_theme.background_color,m_theme.border_color) && ok;
      ok=EnsureRectangle(Name("HEADER"),m_x+1,m_y+1,m_width-2,42,m_theme.header_color,m_theme.border_color) && ok;
      ok=EnsureLabel(Name("TITLE"),m_title,m_x+14,m_y+11,m_theme.title_font_size,m_theme.title_color) && ok;

      const int page_count=m_pages.PageCount();
      const int tabs_y=m_y+50;
      const int available=m_width-20;
      const int tab_width=(page_count>0 ? available/page_count : available);
      for(int i=0;i<page_count;i++)
        {
         const NOAT_DashboardPage page=m_pages.PageAt(i);
         const bool active=(i==m_pages.CurrentIndex());
         ok=EnsureButton(Name("TAB_"+page.id),page.title,m_x+10+i*tab_width,tabs_y,tab_width-3,28,active) && ok;
        }

      const NOAT_DashboardPage current=m_pages.CurrentPage();
      int visible_index=0;
      const int rows_y=m_y+92;
      for(int i=0;i<current.row_count;i++)
        {
         if(!current.rows[i].visible) continue;
         const int row_y=rows_y+visible_index*m_row_height;
         ok=EnsureLabel(Name("ROW_LABEL_"+(string)visible_index),current.rows[i].label,m_x+18,row_y,m_theme.row_font_size,m_theme.label_color) && ok;
         ok=EnsureLabel(Name("ROW_VALUE_"+(string)visible_index),current.rows[i].value,m_x+m_width-18,row_y,m_theme.row_font_size,current.rows[i].value_color,ANCHOR_RIGHT_UPPER) && ok;
         visible_index++;
        }
      HideUnusedRows(visible_index);

      m_state.page_count=page_count;
      m_state.current_page_index=m_pages.CurrentIndex();
      m_state.current_page_id=m_pages.CurrentPageId();
      m_state.render_count++;
      m_state.dirty=false;
      ChartRedraw(m_chart_id);
      return ok;
     }

   bool HandleChartEvent(const int event_id,const string object_name)
     {
      if(!m_state.initialized || event_id!=CHARTEVENT_OBJECT_CLICK) return false;
      const string tab_prefix=Name("TAB_");
      if(StringFind(object_name,tab_prefix)!=0) return false;
      const string page_id=StringSubstr(object_name,StringLen(tab_prefix));
      string error="";
      if(!SetCurrentPage(page_id,error)) return false;
      Render(true);
      return true;
     }

   void Shutdown()
     {
      if(StringLen(m_prefix)>0) ObjectsDeleteAll(m_chart_id,m_prefix);
      ChartRedraw(m_chart_id);
      m_pages.Reset();
      m_state.Reset();
     }

   NOAT_DashboardState GetState() const { return m_state; }
  };

#endif
