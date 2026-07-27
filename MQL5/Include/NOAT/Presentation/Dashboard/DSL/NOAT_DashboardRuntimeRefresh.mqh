#ifndef __NOAT_DASHBOARD_RUNTIME_REFRESH_MQH__
#define __NOAT_DASHBOARD_RUNTIME_REFRESH_MQH__

#include "NOAT_DashboardBuilder.mqh"
#include "NOAT_DashboardAutoLayout.mqh"
#include "NOAT_ComponentRegistry.mqh"

class CNOAT_DashboardRuntimeRefresh
{
private:
   bool m_initialized;
   CNOAT_DashboardBuilder *m_builder;
   CNOAT_DashboardAutoLayout *m_layout;
   CNOAT_ComponentRegistry *m_registry;

   ulong m_last_builder_revision;
   ulong m_last_layout_revision;
   ulong m_refresh_count;
   ulong m_skipped_count;
   ulong m_component_updates;
   string m_last_error;

public:
   CNOAT_DashboardRuntimeRefresh(void)
   {
      m_initialized=false;
      m_builder=NULL;
      m_layout=NULL;
      m_registry=NULL;
      m_last_builder_revision=0;
      m_last_layout_revision=0;
      m_refresh_count=0;
      m_skipped_count=0;
      m_component_updates=0;
      m_last_error="";
   }

   bool Initialize(CNOAT_DashboardBuilder &builder,
                   CNOAT_DashboardAutoLayout &layout,
                   CNOAT_ComponentRegistry &registry)
   {
      if(m_initialized)
         return false;

      m_builder=GetPointer(builder);
      m_layout=GetPointer(layout);
      m_registry=GetPointer(registry);

      m_last_builder_revision=0;
      m_last_layout_revision=0;
      m_refresh_count=0;
      m_skipped_count=0;
      m_component_updates=0;
      m_last_error="";
      m_initialized=true;
      return true;
   }

   bool Shutdown(void)
   {
      m_builder=NULL;
      m_layout=NULL;
      m_registry=NULL;
      m_initialized=false;
      m_last_builder_revision=0;
      m_last_layout_revision=0;
      m_refresh_count=0;
      m_skipped_count=0;
      m_component_updates=0;
      m_last_error="";
      return true;
   }

   bool Refresh(const int active_page_uid)
   {
      if(!m_initialized ||
         m_builder==NULL ||
         m_layout==NULL ||
         m_registry==NULL)
      {
         m_last_error="RuntimeRefresh is not initialized";
         return false;
      }

      if(m_builder.Revision()==m_last_builder_revision &&
         m_layout.Revision()==m_last_layout_revision)
      {
         m_skipped_count++;
         return true;
      }

      if(!m_layout.Compute(*m_builder,active_page_uid))
      {
         m_last_error=m_layout.LastError();
         return false;
      }

      for(int i=0;i<m_layout.RectCount();i++)
      {
         SNOAT_AutoLayoutRect rect;
         if(!m_layout.GetRectAt(i,rect))
            continue;

         CNOAT_ComponentBase *component=m_registry.Find(rect.component_uid);
         if(component==NULL)
            continue;

         if(!component.SetRect(rect.x,rect.y,rect.width,rect.height))
         {
            m_last_error=component.LastError();
            return false;
         }

         component.MarkClean();
         m_component_updates++;
      }

      m_last_builder_revision=m_builder.Revision();
      m_last_layout_revision=m_layout.Revision();
      m_refresh_count++;
      m_last_error="";
      return true;
   }

   ulong RefreshCount(void){ return m_refresh_count; }
   ulong SkippedCount(void){ return m_skipped_count; }
   ulong ComponentUpdates(void){ return m_component_updates; }
   string LastError(void){ return m_last_error; }
};

#endif
