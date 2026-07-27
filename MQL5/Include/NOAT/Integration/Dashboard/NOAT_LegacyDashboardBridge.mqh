#ifndef __NOAT_LEGACY_DASHBOARD_BRIDGE_MQH__
#define __NOAT_LEGACY_DASHBOARD_BRIDGE_MQH__

#include "NOAT_LiveDashboardRuntime.mqh"

enum ENUM_NOAT_LEGACY_DASHBOARD_MODE
{
   NOAT_LEGACY_DASHBOARD_DISABLED=0,
   NOAT_LEGACY_DASHBOARD_SHADOW,
   NOAT_LEGACY_DASHBOARD_PRIMARY
};

class CNOAT_LegacyDashboardBridge
{
private:
   bool m_initialized;
   ENUM_NOAT_LEGACY_DASHBOARD_MODE m_mode;
   bool m_legacy_visible;
   bool m_framework_visible;
   ulong m_switch_count;
   string m_last_error;

public:
   CNOAT_LegacyDashboardBridge(void)
   {
      m_initialized=false;
      m_mode=NOAT_LEGACY_DASHBOARD_SHADOW;
      m_legacy_visible=true;
      m_framework_visible=false;
      m_switch_count=0;
      m_last_error="";
   }

   bool Initialize(const ENUM_NOAT_LEGACY_DASHBOARD_MODE mode)
   {
      if(m_initialized) return false;

      m_initialized=true;
      m_switch_count=0;
      m_last_error="";
      return SetMode(mode);
   }

   bool Shutdown(void)
   {
      m_initialized=false;
      m_mode=NOAT_LEGACY_DASHBOARD_SHADOW;
      m_legacy_visible=true;
      m_framework_visible=false;
      m_switch_count=0;
      m_last_error="";
      return true;
   }

   bool SetMode(const ENUM_NOAT_LEGACY_DASHBOARD_MODE mode)
   {
      if(!m_initialized)
      {
         m_last_error="Legacy bridge is not initialized";
         return false;
      }

      m_mode=mode;

      if(mode==NOAT_LEGACY_DASHBOARD_DISABLED)
      {
         m_legacy_visible=false;
         m_framework_visible=false;
      }
      else if(mode==NOAT_LEGACY_DASHBOARD_SHADOW)
      {
         m_legacy_visible=true;
         m_framework_visible=true;
      }
      else
      {
         m_legacy_visible=false;
         m_framework_visible=true;
      }

      m_switch_count++;
      m_last_error="";
      return true;
   }

   bool IsLegacyVisible(void){ return m_legacy_visible; }
   bool IsFrameworkVisible(void){ return m_framework_visible; }
   ENUM_NOAT_LEGACY_DASHBOARD_MODE Mode(void){ return m_mode; }
   ulong SwitchCount(void){ return m_switch_count; }
   string LastError(void){ return m_last_error; }
};

#endif
