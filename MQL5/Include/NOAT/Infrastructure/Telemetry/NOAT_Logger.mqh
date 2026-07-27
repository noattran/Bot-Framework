#ifndef __NOAT_LOGGER_MQH__
#define __NOAT_LOGGER_MQH__

#include "NOAT_TelemetryManager.mqh"

// Lightweight shared facade. It does not own the telemetry manager.
class CNOAT_Logger
  {
private:
   CNOAT_TelemetryManager *m_manager;
   string                  m_default_source;
   string                  m_last_error;

   bool Write(const ENUM_NOAT_TELEMETRY_LEVEL level,
              const string source,
              const string message,
              const string category)
     {
      m_last_error="";
      if(m_manager==NULL)
        {
         m_last_error="NOAT_LOGGER_NOT_BOUND";
         return false;
        }
      string effective_source=source;
      if(StringLen(effective_source)<=0) effective_source=m_default_source;
      if(StringLen(effective_source)<=0)
        {
         m_last_error="NOAT_LOGGER_SOURCE_EMPTY";
         return false;
        }
      return m_manager.Log(level,effective_source,message,m_last_error,category);
     }

public:
   CNOAT_Logger()
     {
      m_manager=NULL;
      m_default_source="FRAMEWORK";
      m_last_error="";
     }

   bool Bind(CNOAT_TelemetryManager &manager,
             const string default_source="FRAMEWORK")
     {
      m_manager=GetPointer(manager);
      m_default_source=default_source;
      m_last_error="";
      return (m_manager!=NULL);
     }

   void Unbind()
     {
      m_manager=NULL;
      m_last_error="";
     }

   bool IsBound() const { return m_manager!=NULL; }
   string LastError() const { return m_last_error; }
   void SetDefaultSource(const string source) { m_default_source=source; }

   bool Trace(const string message,const string category="GENERAL",const string source="")
     { return Write(NOAT_TELEMETRY_TRACE,source,message,category); }
   bool Debug(const string message,const string category="GENERAL",const string source="")
     { return Write(NOAT_TELEMETRY_DEBUG,source,message,category); }
   bool Info(const string message,const string category="GENERAL",const string source="")
     { return Write(NOAT_TELEMETRY_INFO,source,message,category); }
   bool Warning(const string message,const string category="GENERAL",const string source="")
     { return Write(NOAT_TELEMETRY_WARNING,source,message,category); }
   bool Error(const string message,const string category="GENERAL",const string source="")
     { return Write(NOAT_TELEMETRY_ERROR,source,message,category); }
   bool Fatal(const string message,const string category="GENERAL",const string source="")
     { return Write(NOAT_TELEMETRY_FATAL,source,message,category); }
  };

#endif
