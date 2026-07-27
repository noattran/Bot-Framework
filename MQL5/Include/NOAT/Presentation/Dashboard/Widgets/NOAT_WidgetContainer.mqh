#ifndef __NOAT_WIDGET_CONTAINER_MQH__
#define __NOAT_WIDGET_CONTAINER_MQH__

#include "NOAT_WidgetTypes.mqh"

class CNOAT_WidgetContainer
  {
private:
   NOAT_WidgetModel m_items[NOAT_WIDGET_MAX_ITEMS];
   int              m_count;
   bool             m_dirty;

   int FindIndex(const string key) const
     {
      for(int i=0;i<m_count;i++)
         if(m_items[i].key==key) return i;
      return -1;
     }

   bool Upsert(const string key,
               const ENUM_NOAT_WIDGET_TYPE type,
               const string label,
               const string value,
               const color text_color,
               const color value_color,
               const int height,
               string &error)
     {
      error="";
      if(StringLen(key)<=0)
        { error="WIDGET_KEY_EMPTY"; return false; }

      int index=FindIndex(key);
      if(index<0)
        {
         if(m_count>=NOAT_WIDGET_MAX_ITEMS)
           { error="WIDGET_CAPACITY_REACHED"; return false; }
         index=m_count;
         m_items[index].Reset();
         m_items[index].key=key;
         m_count++;
        }

      const bool changed=(m_items[index].type!=type ||
                          m_items[index].label!=label ||
                          m_items[index].value!=value ||
                          m_items[index].style.text_color!=text_color ||
                          m_items[index].style.value_color!=value_color ||
                          m_items[index].preferred_height!=height ||
                          !m_items[index].visible);

      m_items[index].type=type;
      m_items[index].label=label;
      m_items[index].value=value;
      m_items[index].style.text_color=text_color;
      m_items[index].style.value_color=value_color;
      m_items[index].preferred_height=height;
      m_items[index].visible=true;
      if(changed) m_dirty=true;
      return true;
     }

public:
   CNOAT_WidgetContainer() { Reset(); }

   void Reset()
     {
      m_count=0;
      m_dirty=true;
      for(int i=0;i<NOAT_WIDGET_MAX_ITEMS;i++) m_items[i].Reset();
     }

   bool AddLabel(const string key,const string text,string &error,const color text_color=clrWhite)
     {
      return Upsert(key,NOAT_WIDGET_LABEL,text,"",text_color,text_color,22,error);
     }

   bool AddValue(const string key,const string label,const string value,string &error,const color value_color=clrWhite)
     {
      return Upsert(key,NOAT_WIDGET_VALUE,label,value,C'190,205,220',value_color,24,error);
     }

   bool AddStatus(const string key,const string label,const string status,string &error,const color status_color=clrLime)
     {
      return Upsert(key,NOAT_WIDGET_STATUS,label,status,C'190,205,220',status_color,26,error);
     }

   bool AddSection(const string key,const string title,string &error,const color title_color=C'255,215,64')
     {
      return Upsert(key,NOAT_WIDGET_SECTION,title,"",title_color,title_color,30,error);
     }

   bool AddSeparator(const string key,string &error)
     {
      return Upsert(key,NOAT_WIDGET_SEPARATOR,"","",C'78,96,120',C'78,96,120',12,error);
     }

   bool SetVisible(const string key,const bool visible,string &error)
     {
      error="";
      const int index=FindIndex(key);
      if(index<0)
        { error="WIDGET_NOT_FOUND:"+key; return false; }
      if(m_items[index].visible!=visible)
        {
         m_items[index].visible=visible;
         m_dirty=true;
        }
      return true;
     }

   int Count() const { return m_count; }
   bool IsDirty() const { return m_dirty; }
   void ClearDirty() { m_dirty=false; }

   NOAT_WidgetModel ItemAt(const int index) const
     {
      NOAT_WidgetModel empty;
      empty.Reset();
      empty.visible=false;
      if(index<0 || index>=m_count) return empty;
      return m_items[index];
     }
  };

#endif
