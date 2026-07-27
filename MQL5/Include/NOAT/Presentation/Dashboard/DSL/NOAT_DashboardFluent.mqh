#ifndef __NOAT_DASHBOARD_FLUENT_MQH__
#define __NOAT_DASHBOARD_FLUENT_MQH__

#include "NOAT_DashboardBuilder.mqh"

class CNOAT_DashboardFluent
{
private:
   CNOAT_DashboardBuilder m_builder;
   bool m_initialized;
   bool m_ok;
   string m_last_error;

   CNOAT_DashboardFluent *Self(void)
   {
      return GetPointer(this);
   }

   void Capture(const bool result)
   {
      if(result)
         return;

      m_ok=false;
      m_last_error=m_builder.LastError();
   }

public:
   CNOAT_DashboardFluent(void)
   {
      m_initialized=false;
      m_ok=true;
      m_last_error="";
   }

   bool Initialize(const string dashboard_id)
   {
      if(!m_builder.Initialize(dashboard_id))
      {
         m_last_error=m_builder.LastError();
         return false;
      }

      m_initialized=true;
      m_ok=true;
      m_last_error="";
      return true;
   }

   bool Shutdown(void)
   {
      m_initialized=false;
      m_ok=true;
      m_last_error="";
      return m_builder.Shutdown();
   }

   CNOAT_DashboardFluent *Page(const string name)
   {
      Capture(m_builder.Page(name));
      return Self();
   }

   CNOAT_DashboardFluent *Section(const string name)
   {
      Capture(m_builder.Section(name));
      return Self();
   }

   CNOAT_DashboardFluent *TitleCard(const string id,const string title,const string subtitle="")
   {
      Capture(m_builder.TitleCard(id,title,subtitle));
      return Self();
   }

   CNOAT_DashboardFluent *MetricCard(const string id,const string title,const double value,const string unit="")
   {
      Capture(m_builder.MetricCard(id,title,value,unit));
      return Self();
   }

   CNOAT_DashboardFluent *StatusCard(const string id,const string title,const int status,const string message="")
   {
      Capture(m_builder.StatusCard(id,title,status,message));
      return Self();
   }

   CNOAT_DashboardFluent *ProgressCard(const string id,const string title,const double minimum,const double maximum,const double value)
   {
      Capture(m_builder.ProgressCard(id,title,minimum,maximum,value));
      return Self();
   }

   CNOAT_DashboardFluent *StatisticRow(const string id,const string title,const double value,const string unit="")
   {
      Capture(m_builder.StatisticRow(id,title,value,unit));
      return Self();
   }

   CNOAT_DashboardFluent *InfoBanner(const string id,const string message)
   {
      Capture(m_builder.InfoBanner(id,message));
      return Self();
   }

   CNOAT_DashboardFluent *WarningBanner(const string id,const string message)
   {
      Capture(m_builder.WarningBanner(id,message));
      return Self();
   }

   CNOAT_DashboardBuilder *Builder(void)
   {
      return GetPointer(m_builder);
   }

   bool Ok(void){ return m_ok; }
   string LastError(void){ return m_last_error; }
};

#endif
