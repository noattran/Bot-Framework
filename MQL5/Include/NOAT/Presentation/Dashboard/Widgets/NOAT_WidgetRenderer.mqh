#ifndef __NOAT_WIDGET_RENDERER_MQH__
#define __NOAT_WIDGET_RENDERER_MQH__

#include "NOAT_WidgetContainer.mqh"
#include "../NOAT_DashboardTheme.mqh"

class CNOAT_WidgetRenderer
  {
private:
   long                   m_chart_id;
   int                    m_subwindow;
   string                 m_prefix;
   string                 m_font_name;
   NOAT_WidgetRenderStats m_stats;

   string Name(const string suffix) const { return m_prefix+suffix; }

   bool EnsureLabel(const string name,
                    const string text,
                    const int x,
                    const int y,
                    const int font_size,
                    const color text_color,
                    const ENUM_ANCHOR_POINT anchor)
     {
      bool created=false;
      if(ObjectFind(m_chart_id,name)<0)
        {
         if(!ObjectCreate(m_chart_id,name,OBJ_LABEL,m_subwindow,0,0)) return false;
         ObjectSetInteger(m_chart_id,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
         ObjectSetInteger(m_chart_id,name,OBJPROP_SELECTABLE,false);
         ObjectSetInteger(m_chart_id,name,OBJPROP_HIDDEN,true);
         created=true;
        }
      ObjectSetInteger(m_chart_id,name,OBJPROP_XDISTANCE,x);
      ObjectSetInteger(m_chart_id,name,OBJPROP_YDISTANCE,y);
      ObjectSetInteger(m_chart_id,name,OBJPROP_ANCHOR,anchor);
      ObjectSetInteger(m_chart_id,name,OBJPROP_FONTSIZE,font_size);
      ObjectSetInteger(m_chart_id,name,OBJPROP_COLOR,text_color);
      ObjectSetString(m_chart_id,name,OBJPROP_FONT,m_font_name);
      ObjectSetString(m_chart_id,name,OBJPROP_TEXT,text);
      if(created) m_stats.objects_created++; else m_stats.objects_updated++;
      return true;
     }

   bool EnsureLine(const string name,const int x,const int y,const int width,const color line_color)
     {
      bool created=false;
      if(ObjectFind(m_chart_id,name)<0)
        {
         if(!ObjectCreate(m_chart_id,name,OBJ_RECTANGLE_LABEL,m_subwindow,0,0)) return false;
         ObjectSetInteger(m_chart_id,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
         ObjectSetInteger(m_chart_id,name,OBJPROP_SELECTABLE,false);
         ObjectSetInteger(m_chart_id,name,OBJPROP_HIDDEN,true);
         created=true;
        }
      ObjectSetInteger(m_chart_id,name,OBJPROP_XDISTANCE,x);
      ObjectSetInteger(m_chart_id,name,OBJPROP_YDISTANCE,y);
      ObjectSetInteger(m_chart_id,name,OBJPROP_XSIZE,width);
      ObjectSetInteger(m_chart_id,name,OBJPROP_YSIZE,1);
      ObjectSetInteger(m_chart_id,name,OBJPROP_BGCOLOR,line_color);
      ObjectSetInteger(m_chart_id,name,OBJPROP_BORDER_COLOR,line_color);
      if(created) m_stats.objects_created++; else m_stats.objects_updated++;
      return true;
     }

   void HideSlot(const int slot)
     {
      const string left=Name("W_"+(string)slot+"_L");
      const string right=Name("W_"+(string)slot+"_R");
      const string line=Name("W_"+(string)slot+"_S");
      if(ObjectFind(m_chart_id,left)>=0) ObjectSetString(m_chart_id,left,OBJPROP_TEXT,"");
      if(ObjectFind(m_chart_id,right)>=0) ObjectSetString(m_chart_id,right,OBJPROP_TEXT,"");
      if(ObjectFind(m_chart_id,line)>=0)
        {
         ObjectSetInteger(m_chart_id,line,OBJPROP_XSIZE,0);
         ObjectSetInteger(m_chart_id,line,OBJPROP_YSIZE,0);
        }
      m_stats.objects_hidden++;
     }

public:
   CNOAT_WidgetRenderer()
     {
      m_chart_id=0;
      m_subwindow=0;
      m_prefix="NOAT_WIDGET_";
      m_font_name="Arial";
      m_stats.Reset();
     }

   void Configure(const long chart_id,const int subwindow,const string prefix,const string font_name)
     {
      m_chart_id=chart_id;
      m_subwindow=subwindow;
      m_prefix=prefix;
      m_font_name=font_name;
     }

   bool Render(CNOAT_WidgetContainer &container,
               const int x,
               const int y,
               const int width,
               const NOAT_DashboardTheme &theme,
               const bool force=false)
     {
      if(!force && !container.IsDirty()) return true;

      bool ok=true;
      int cursor_y=y;
      int slot=0;
      m_stats.visible_widgets=0;

      for(int i=0;i<container.Count();i++)
        {
         const NOAT_WidgetModel item=container.ItemAt(i);
         if(!item.visible) continue;

         const string left=Name("W_"+(string)slot+"_L");
         const string right=Name("W_"+(string)slot+"_R");
         const string line=Name("W_"+(string)slot+"_S");

         if(item.type==NOAT_WIDGET_SEPARATOR)
           {
            ok=EnsureLine(line,x,cursor_y+5,width,item.style.text_color) && ok;
            if(ObjectFind(m_chart_id,left)>=0) ObjectSetString(m_chart_id,left,OBJPROP_TEXT,"");
            if(ObjectFind(m_chart_id,right)>=0) ObjectSetString(m_chart_id,right,OBJPROP_TEXT,"");
           }
         else if(item.type==NOAT_WIDGET_SECTION)
           {
            ok=EnsureLabel(left,item.label,x,cursor_y,theme.row_font_size+1,item.style.text_color,ANCHOR_LEFT_UPPER) && ok;
            if(ObjectFind(m_chart_id,right)>=0) ObjectSetString(m_chart_id,right,OBJPROP_TEXT,"");
            if(ObjectFind(m_chart_id,line)>=0) ObjectSetInteger(m_chart_id,line,OBJPROP_XSIZE,0);
           }
         else if(item.type==NOAT_WIDGET_LABEL)
           {
            ok=EnsureLabel(left,item.label,x,cursor_y,theme.row_font_size,item.style.text_color,ANCHOR_LEFT_UPPER) && ok;
            if(ObjectFind(m_chart_id,right)>=0) ObjectSetString(m_chart_id,right,OBJPROP_TEXT,"");
            if(ObjectFind(m_chart_id,line)>=0) ObjectSetInteger(m_chart_id,line,OBJPROP_XSIZE,0);
           }
         else
           {
            ok=EnsureLabel(left,item.label,x,cursor_y,theme.row_font_size,item.style.text_color,ANCHOR_LEFT_UPPER) && ok;
            ok=EnsureLabel(right,item.value,x+width,cursor_y,theme.row_font_size,item.style.value_color,ANCHOR_RIGHT_UPPER) && ok;
            if(ObjectFind(m_chart_id,line)>=0) ObjectSetInteger(m_chart_id,line,OBJPROP_XSIZE,0);
           }

         cursor_y+=item.preferred_height;
         slot++;
         m_stats.visible_widgets++;
        }

      for(int i=slot;i<NOAT_WIDGET_MAX_ITEMS;i++) HideSlot(i);
      m_stats.render_calls++;
      container.ClearDirty();
      ChartRedraw(m_chart_id);
      return ok;
     }

   void Shutdown()
     {
      if(StringLen(m_prefix)>0) ObjectsDeleteAll(m_chart_id,m_prefix);
      ChartRedraw(m_chart_id);
     }

   NOAT_WidgetRenderStats GetStats() const { return m_stats; }
  };

#endif
