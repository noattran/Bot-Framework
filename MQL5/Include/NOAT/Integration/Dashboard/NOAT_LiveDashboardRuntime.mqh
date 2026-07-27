#ifndef __NOAT_LIVE_DASHBOARD_RUNTIME_MQH__
#define __NOAT_LIVE_DASHBOARD_RUNTIME_MQH__

#include "NOAT_FrameworkStateAdapter.mqh"
#include "NOAT_DashboardDataBinding.mqh"
#include "NOAT_DashboardController.mqh"

class CNOAT_LiveDashboardRuntime
{
private:
   bool m_initialized;
   CNOAT_FrameworkStateAdapter *m_adapter;
   CNOAT_DashboardDataBinding *m_binding;
   CNOAT_DashboardController *m_controller;
   SNOAT_DashboardState m_state;
   ulong m_tick_count;
   ulong m_refresh_count;
   string m_last_error;

public:
   CNOAT_LiveDashboardRuntime(void)
   {
      m_initialized=false;
      m_adapter=NULL;
      m_binding=NULL;
      m_controller=NULL;
      NOAT_ResetDashboardState(m_state);
      m_tick_count=0;
      m_refresh_count=0;
      m_last_error="";
   }

   bool Initialize(CNOAT_FrameworkStateAdapter &adapter,
                   CNOAT_DashboardDataBinding &binding,
                   CNOAT_DashboardController &controller)
   {
      if(m_initialized) return false;

      m_adapter=GetPointer(adapter);
      m_binding=GetPointer(binding);
      m_controller=GetPointer(controller);
      NOAT_ResetDashboardState(m_state);
      m_tick_count=0;
      m_refresh_count=0;
      m_last_error="";
      m_initialized=true;
      return true;
   }

   bool Shutdown(void)
   {
      m_adapter=NULL;
      m_binding=NULL;
      m_controller=NULL;
      NOAT_ResetDashboardState(m_state);
      m_tick_count=0;
      m_refresh_count=0;
      m_last_error="";
      m_initialized=false;
      return true;
   }

   bool Update(const SNOAT_FrameworkSnapshot &snapshot)
   {
      if(!m_initialized ||
         m_adapter==NULL ||
         m_binding==NULL ||
         m_controller==NULL)
      {
         m_last_error="LiveDashboardRuntime is not initialized";
         return false;
      }

      if(!m_adapter.Adapt(snapshot,m_state))
      {
         m_last_error=m_adapter.LastError();
         return false;
      }

      if(!m_binding.Update(m_state))
      {
         m_last_error=m_binding.LastError();
         return false;
      }

      m_tick_count++;
      m_refresh_count++;
      m_last_error="";
      return true;
   }

   bool HandleChartEvent(const int id,
                         const long &lparam,
                         const double &dparam,
                         const string &sparam)
   {
      if(m_controller==NULL)
         return false;

      return m_controller.HandleChartEvent(id,lparam,dparam,sparam);
   }

   string ActivePage(void)
   {
      if(m_controller==NULL) return "";
      return m_controller.ActivePage();
   }

   SNOAT_DashboardState State(void){ return m_state; }
   ulong TickCount(void){ return m_tick_count; }
   ulong RefreshCount(void){ return m_refresh_count; }
   string LastError(void){ return m_last_error; }
};

#endif
