#ifndef __NOAT_COMPONENT_BASE_MQH__
#define __NOAT_COMPONENT_BASE_MQH__

#include "NOAT_ComponentTypes.mqh"

class CNOAT_ComponentBase
{
protected:
   bool m_initialized;
   string m_id;
   ENUM_NOAT_COMPONENT_TYPE m_type;
   SNOAT_ComponentRect m_rect;
   bool m_visible;
   bool m_enabled;
   bool m_dirty;
   ulong m_revision;
   ENUM_NOAT_COMPONENT_RESULT m_last_result;
   string m_last_error;

   bool Touch(void)
   {
      if(!m_initialized)
      {
         m_last_error="Component is not initialized";
         m_last_result=NOAT_COMPONENT_RESULT_FAILED;
         return false;
      }

      m_dirty=true;
      m_revision++;
      m_last_result=NOAT_COMPONENT_RESULT_SUCCESS;
      m_last_error="";
      return true;
   }

public:
   CNOAT_ComponentBase(void)
   {
      m_initialized=false;
      m_id="";
      m_type=NOAT_COMPONENT_UNKNOWN;
      NOAT_ResetComponentRect(m_rect);
      m_visible=true;
      m_enabled=true;
      m_dirty=false;
      m_revision=0;
      m_last_result=NOAT_COMPONENT_RESULT_NONE;
      m_last_error="";
   }

   virtual ~CNOAT_ComponentBase(void)
   {
      Shutdown();
   }

   bool Initialize(const string id,const ENUM_NOAT_COMPONENT_TYPE type)
   {
      if(m_initialized)
      {
         m_last_error="Component is already initialized";
         return false;
      }

      string normalized=id;
      StringTrimLeft(normalized);
      StringTrimRight(normalized);

      if(normalized=="")
      {
         m_last_error="Component id is empty";
         return false;
      }

      m_id=normalized;
      m_type=type;
      NOAT_ResetComponentRect(m_rect);
      m_visible=true;
      m_enabled=true;
      m_dirty=true;
      m_revision=1;
      m_last_result=NOAT_COMPONENT_RESULT_SUCCESS;
      m_last_error="";
      m_initialized=true;
      return true;
   }

   virtual bool Shutdown(void)
   {
      m_initialized=false;
      m_id="";
      m_type=NOAT_COMPONENT_UNKNOWN;
      NOAT_ResetComponentRect(m_rect);
      m_visible=true;
      m_enabled=true;
      m_dirty=false;
      m_revision=0;
      m_last_result=NOAT_COMPONENT_RESULT_NONE;
      m_last_error="";
      return true;
   }

   bool SetRect(const int x,const int y,const int width,const int height)
   {
      if(width<0 || height<0)
      {
         m_last_error="Component size must be non-negative";
         return false;
      }

      if(m_rect.x==x && m_rect.y==y &&
         m_rect.width==width && m_rect.height==height)
      {
         m_last_result=NOAT_COMPONENT_RESULT_SKIPPED;
         return true;
      }

      m_rect.x=x;
      m_rect.y=y;
      m_rect.width=width;
      m_rect.height=height;
      return Touch();
   }

   bool SetVisible(const bool visible)
   {
      if(m_visible==visible)
      {
         m_last_result=NOAT_COMPONENT_RESULT_SKIPPED;
         return true;
      }

      m_visible=visible;
      return Touch();
   }

   bool SetEnabled(const bool enabled)
   {
      if(m_enabled==enabled)
      {
         m_last_result=NOAT_COMPONENT_RESULT_SKIPPED;
         return true;
      }

      m_enabled=enabled;
      return Touch();
   }

   bool MarkClean(void)
   {
      if(!m_initialized)
         return false;

      m_dirty=false;
      m_last_result=NOAT_COMPONENT_RESULT_SUCCESS;
      return true;
   }

   bool IsInitialized(void){ return m_initialized; }
   string Id(void){ return m_id; }
   ENUM_NOAT_COMPONENT_TYPE Type(void){ return m_type; }
   int X(void){ return m_rect.x; }
   int Y(void){ return m_rect.y; }
   int Width(void){ return m_rect.width; }
   int Height(void){ return m_rect.height; }
   bool IsVisible(void){ return m_visible; }
   bool IsEnabled(void){ return m_enabled; }
   bool IsDirty(void){ return m_dirty; }
   ulong Revision(void){ return m_revision; }
   ENUM_NOAT_COMPONENT_RESULT LastResult(void){ return m_last_result; }
   string LastError(void){ return m_last_error; }
};

#endif
