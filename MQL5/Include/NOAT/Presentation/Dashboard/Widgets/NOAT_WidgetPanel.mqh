#ifndef __NOAT_WIDGET_PANEL_MQH__
#define __NOAT_WIDGET_PANEL_MQH__

#include "NOAT_WidgetRenderer.mqh"

class CNOAT_WidgetPanel
  {
private:
   long                   m_chart_id;
   int                    m_subwindow;
   string                 m_prefix;
   string                 m_title;
   int                    m_x;
   int                    m_y;
   int                    m_width;
   int                    m_height;
   bool                   m_initialized;
   NOAT_DashboardTheme    m_theme;
   CNOAT_WidgetContainer  m_widgets;
   CNOAT_WidgetRenderer   m_renderer;

   string Name(const string suffix) const { return m_prefix+suffix; }

   bool EnsureRectangle(const string name,const int x,const int y,const int width,const int height,const color bg,const color border)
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
      ObjectSetInteger(m_chart_id,name,OBJPROP_BGCOLOR,bg);
      ObjectSetInteger(m_chart_id,name,OBJPROP_BORDER_COLOR,border);
      return true;
     }

   bool EnsureTitle()
     {
      const string name=Name("TITLE");
      if(ObjectFind(m_chart_id,name)<0)
        {
         if(!ObjectCreate(m_chart_id,name,OBJ_LABEL,m_subwindow,0,0)) return false;
         ObjectSetInteger(m_chart_id,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
         ObjectSetInteger(m_chart_id,name,OBJPROP_SELECTABLE,false);
         ObjectSetInteger(m_chart_id,name,OBJPROP_HIDDEN,true);
        }
      ObjectSetInteger(m_chart_id,name,OBJPROP_XDISTANCE,m_x+14);
      ObjectSetInteger(m_chart_id,name,OBJPROP_YDISTANCE,m_y+11);
      ObjectSetInteger(m_chart_id,name,OBJPROP_FONTSIZE,m_theme.title_font_size);
      ObjectSetInteger(m_chart_id,name,OBJPROP_COLOR,m_theme.title_color);
      ObjectSetString(m_chart_id,name,OBJPROP_FONT,m_theme.font_name);
      ObjectSetString(m_chart_id,name,OBJPROP_TEXT,m_title);
      return true;
     }

public:
   CNOAT_WidgetPanel()
     {
      m_chart_id=0;
      m_subwindow=0;
      m_prefix="NOAT_WIDGET_PANEL_";
      m_title="NOAT WIDGETS";
      m_x=14;
      m_y=24;
      m_width=470;
      m_height=430;
      m_initialized=false;
      m_theme.SetDefault();
     }

   bool Initialize(const long chart_id,const string instance_id,const string title,string &error,const int x=14,const int y=24,const int width=470,const int height=430,const int subwindow=0)
     {
      error="";
      if(m_initialized)
        { error="WIDGET_PANEL_ALREADY_INITIALIZED"; return false; }
      if(StringLen(instance_id)<=0)
        { error="WIDGET_PANEL_INSTANCE_EMPTY"; return false; }
      if(width<320 || height<240)
        { error="WIDGET_PANEL_SIZE_TOO_SMALL"; return false; }

      m_chart_id=chart_id;
      m_subwindow=subwindow;
      m_prefix="NOAT_WIDGET_PANEL_"+instance_id+"_";
      m_title=title;
      m_x=x;
      m_y=y;
      m_width=width;
      m_height=height;
      m_widgets.Reset();
      m_renderer.Configure(chart_id,subwindow,m_prefix+"CONTENT_",m_theme.font_name);
      m_initialized=true;
      return true;
     }

   bool AddLabel(const string key,const string text,string &error,const color text_color=clrWhite)
     { return m_widgets.AddLabel(key,text,error,text_color); }
   bool AddValue(const string key,const string label,const string value,string &error,const color value_color=clrWhite)
     { return m_widgets.AddValue(key,label,value,error,value_color); }
   bool AddStatus(const string key,const string label,const string status,string &error,const color status_color=clrLime)
     { return m_widgets.AddStatus(key,label,status,error,status_color); }
   bool AddSection(const string key,const string title,string &error,const color title_color=C'255,215,64')
     { return m_widgets.AddSection(key,title,error,title_color); }
   bool AddSeparator(const string key,string &error)
     { return m_widgets.AddSeparator(key,error); }
   bool SetWidgetVisible(const string key,const bool visible,string &error)
     { return m_widgets.SetVisible(key,visible,error); }

   bool Render(const bool force=false)
     {
      if(!m_initialized) return false;
      if(!force && !m_widgets.IsDirty()) return true;
      bool ok=true;
      ok=EnsureRectangle(Name("BACKGROUND"),m_x,m_y,m_width,m_height,m_theme.background_color,m_theme.border_color) && ok;
      ok=EnsureRectangle(Name("HEADER"),m_x+1,m_y+1,m_width-2,42,m_theme.header_color,m_theme.border_color) && ok;
      ok=EnsureTitle() && ok;
      ok=m_renderer.Render(m_widgets,m_x+18,m_y+58,m_width-36,m_theme,force) && ok;
      return ok;
     }

   void Shutdown()
     {
      m_renderer.Shutdown();
      if(StringLen(m_prefix)>0) ObjectsDeleteAll(m_chart_id,m_prefix);
      ChartRedraw(m_chart_id);
      m_widgets.Reset();
      m_initialized=false;
     }

   int WidgetCount() const { return m_widgets.Count(); }
   NOAT_WidgetRenderStats GetRenderStats() const { return m_renderer.GetStats(); }
  };

#endif
