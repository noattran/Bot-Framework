#ifndef __NOAT_WIDGET_LAYOUT_BINDING_MQH__
#define __NOAT_WIDGET_LAYOUT_BINDING_MQH__

#include "../Widgets/NOAT_WidgetBase.mqh"
#include "../Layout/NOAT_LayoutBase.mqh"

class CNOAT_WidgetLayoutBinding
{
private:
   bool m_initialized;
   int m_widget_uid;
   int m_layout_owner_uid;
   ulong m_last_layout_revision;
   string m_last_error;

public:
   CNOAT_WidgetLayoutBinding(void)
   {
      m_initialized=false;
      m_widget_uid=-1;
      m_layout_owner_uid=-1;
      m_last_layout_revision=0;
      m_last_error="";
   }

   bool Initialize(const int widget_uid,const int layout_owner_uid)
   {
      if(m_initialized){ m_last_error="Binding is already initialized"; return false; }
      if(widget_uid<0 || layout_owner_uid<0){ m_last_error="Binding UIDs must be non-negative"; return false; }
      m_widget_uid=widget_uid;
      m_layout_owner_uid=layout_owner_uid;
      m_last_layout_revision=0;
      m_initialized=true;
      m_last_error="";
      return true;
   }

   bool Shutdown(void)
   {
      m_initialized=false;
      m_widget_uid=-1;
      m_layout_owner_uid=-1;
      m_last_layout_revision=0;
      m_last_error="";
      return true;
   }

   bool Apply(CNOAT_LayoutBase &layout,CNOAT_WidgetBase &widget)
   {
      if(!m_initialized){ m_last_error="Binding is not initialized"; return false; }
      if(!layout.IsInitialized() || !widget.IsInitialized()){ m_last_error="Layout or widget is not initialized"; return false; }
      if(widget.OwnerUid()!=m_layout_owner_uid){ m_last_error="Widget owner UID does not match binding owner UID"; return false; }

      SNOAT_LayoutItem item;
      if(!layout.GetItem(m_widget_uid,item)){ m_last_error="Layout item not found"; return false; }

      if(!widget.SetRect(item.assigned_rect.x,item.assigned_rect.y,
                         item.assigned_rect.width,item.assigned_rect.height))
      {
         m_last_error=widget.LastError();
         return false;
      }

      m_last_layout_revision=layout.Revision();
      m_last_error="";
      return true;
   }

   bool IsInitialized(void){ return m_initialized; }
   int WidgetUid(void){ return m_widget_uid; }
   int LayoutOwnerUid(void){ return m_layout_owner_uid; }
   ulong LastLayoutRevision(void){ return m_last_layout_revision; }
   string LastError(void){ return m_last_error; }
};

#endif
