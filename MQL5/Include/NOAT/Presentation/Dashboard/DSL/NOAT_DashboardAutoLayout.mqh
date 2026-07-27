#ifndef __NOAT_DASHBOARD_AUTO_LAYOUT_MQH__
#define __NOAT_DASHBOARD_AUTO_LAYOUT_MQH__

#include "NOAT_DashboardBuilder.mqh"

enum ENUM_NOAT_AUTO_LAYOUT_MODE
{
   NOAT_AUTO_LAYOUT_VERTICAL=0,
   NOAT_AUTO_LAYOUT_TWO_COLUMN
};

struct SNOAT_AutoLayoutRect
{
   int component_uid;
   int x;
   int y;
   int width;
   int height;
};

class CNOAT_DashboardAutoLayout
{
private:
   bool m_initialized;
   int m_x;
   int m_y;
   int m_width;
   int m_height;
   int m_padding;
   int m_gap;
   ENUM_NOAT_AUTO_LAYOUT_MODE m_mode;
   SNOAT_AutoLayoutRect m_rects[];
   ulong m_revision;
   string m_last_error;

   int PreferredHeight(const ENUM_NOAT_DSL_COMPONENT_KIND kind)
   {
      switch(kind)
      {
         case NOAT_DSL_COMPONENT_TITLE_CARD: return 50;
         case NOAT_DSL_COMPONENT_METRIC_CARD: return 64;
         case NOAT_DSL_COMPONENT_STATUS_CARD: return 64;
         case NOAT_DSL_COMPONENT_PROGRESS_CARD: return 64;
         case NOAT_DSL_COMPONENT_SECTION_HEADER: return 24;
         case NOAT_DSL_COMPONENT_STATISTIC_ROW: return 28;
         case NOAT_DSL_COMPONENT_DEBUG_ITEM: return 36;
         case NOAT_DSL_COMPONENT_DECISION_ITEM: return 36;
         case NOAT_DSL_COMPONENT_INFO_BANNER: return 28;
         case NOAT_DSL_COMPONENT_WARNING_BANNER: return 28;
         default: return 32;
      }
   }

public:
   CNOAT_DashboardAutoLayout(void)
   {
      m_initialized=false;
      m_x=0;
      m_y=0;
      m_width=0;
      m_height=0;
      m_padding=8;
      m_gap=8;
      m_mode=NOAT_AUTO_LAYOUT_VERTICAL;
      ArrayResize(m_rects,0);
      m_revision=0;
      m_last_error="";
   }

   bool Initialize(const int x,const int y,const int width,const int height)
   {
      if(m_initialized || width<=0 || height<=0)
      {
         m_last_error="Invalid AutoLayout initialization";
         return false;
      }

      m_x=x;
      m_y=y;
      m_width=width;
      m_height=height;
      m_initialized=true;
      m_revision=1;
      m_last_error="";
      return true;
   }

   bool Shutdown(void)
   {
      ArrayResize(m_rects,0);
      m_initialized=false;
      m_revision=0;
      m_last_error="";
      return true;
   }

   bool SetPadding(const int padding)
   {
      if(padding<0) return false;
      m_padding=padding;
      m_revision++;
      return true;
   }

   bool SetGap(const int gap)
   {
      if(gap<0) return false;
      m_gap=gap;
      m_revision++;
      return true;
   }

   bool SetMode(const ENUM_NOAT_AUTO_LAYOUT_MODE mode)
   {
      m_mode=mode;
      m_revision++;
      return true;
   }

   bool Compute(CNOAT_DashboardBuilder &builder,const int page_uid)
   {
      if(!m_initialized)
      {
         m_last_error="AutoLayout is not initialized";
         return false;
      }

      ArrayResize(m_rects,0);

      int cursor_y=m_y+m_padding;
      int row_x=m_x+m_padding;
      int row_column=0;
      const int inner_width=m_width-(m_padding*2);
      const int column_width=(inner_width-m_gap)/2;

      for(int i=0;i<builder.ComponentCount();i++)
      {
         SNOAT_DSLComponent component;
         if(!builder.GetComponentAt(i,component))
            continue;

         if(component.page_uid!=page_uid || !component.visible)
            continue;

         const int count=ArraySize(m_rects);
         if(ArrayResize(m_rects,count+1)!=(count+1))
            return false;

         const int preferred_height=PreferredHeight(component.kind);

         m_rects[count].component_uid=component.uid;

         if(m_mode==NOAT_AUTO_LAYOUT_VERTICAL ||
            component.kind==NOAT_DSL_COMPONENT_TITLE_CARD ||
            component.kind==NOAT_DSL_COMPONENT_WARNING_BANNER ||
            component.kind==NOAT_DSL_COMPONENT_INFO_BANNER)
         {
            if(row_column!=0)
            {
               cursor_y+=preferred_height+m_gap;
               row_column=0;
            }

            m_rects[count].x=m_x+m_padding;
            m_rects[count].y=cursor_y;
            m_rects[count].width=inner_width;
            m_rects[count].height=preferred_height;
            cursor_y+=preferred_height+m_gap;
         }
         else
         {
            m_rects[count].x=row_x+(row_column*(column_width+m_gap));
            m_rects[count].y=cursor_y;
            m_rects[count].width=column_width;
            m_rects[count].height=preferred_height;

            row_column++;

            if(row_column>=2)
            {
               row_column=0;
               cursor_y+=preferred_height+m_gap;
            }
         }
      }

      m_revision++;
      m_last_error="";
      return true;
   }

   bool GetRectAt(const int index,SNOAT_AutoLayoutRect &rect)
   {
      if(index<0 || index>=ArraySize(m_rects))
         return false;

      rect=m_rects[index];
      return true;
   }

   int RectCount(void){ return ArraySize(m_rects); }
   ulong Revision(void){ return m_revision; }
   string LastError(void){ return m_last_error; }
};

#endif
