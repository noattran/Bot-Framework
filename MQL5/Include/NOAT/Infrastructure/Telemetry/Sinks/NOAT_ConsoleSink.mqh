#ifndef __NOAT_CONSOLE_SINK_MQH__
#define __NOAT_CONSOLE_SINK_MQH__

#include "../NOAT_ITelemetrySink.mqh"

class CNOAT_ConsoleSink : public INOAT_TelemetrySink
  {
private:
   string                    m_id;
   bool                      m_enabled;
   ENUM_NOAT_TELEMETRY_LEVEL m_minimum_level;
   bool                      m_include_context;

   string FormatRecord(const NOAT_TelemetryRecord &record) const
     {
      string text="NOAT ["+NOAT_TelemetryLevelToString(record.level)+"]";
      text+=" ["+NOAT_TelemetryKindToString(record.kind)+"]";
      text+=" ["+record.source+"]";
      if(StringLen(record.category)>0) text+=" ["+record.category+"]";
      text+=" "+record.message;

      if(m_include_context)
        {
         if(StringLen(record.symbol)>0) text+=" symbol="+record.symbol;
         if(StringLen(record.strategy_id)>0) text+=" strategy="+record.strategy_id;
         if(StringLen(record.correlation_id)>0) text+=" correlation="+record.correlation_id;
         if(record.event_sequence>0) text+=" event#="+(string)record.event_sequence;
         text+=" record#="+(string)record.sequence;
        }
      return text;
     }

public:
   CNOAT_ConsoleSink(const string id="CONSOLE",
                     const ENUM_NOAT_TELEMETRY_LEVEL minimum_level=NOAT_TELEMETRY_INFO,
                     const bool include_context=true)
     {
      m_id=id;
      m_enabled=true;
      m_minimum_level=minimum_level;
      m_include_context=include_context;
     }

   virtual string SinkId() const { return m_id; }
   virtual bool IsEnabled() const { return m_enabled; }
   virtual void SetEnabled(const bool enabled) { m_enabled=enabled; }
   virtual ENUM_NOAT_TELEMETRY_LEVEL MinimumLevel() const { return m_minimum_level; }

   void SetMinimumLevel(const ENUM_NOAT_TELEMETRY_LEVEL level) { m_minimum_level=level; }
   void SetIncludeContext(const bool enabled) { m_include_context=enabled; }

   virtual bool Write(const NOAT_TelemetryRecord &record,string &error)
     {
      error="";
      if(!m_enabled) return true;
      if(record.level<m_minimum_level) return true;
      if(!record.IsValid()) { error="TELEMETRY_CONSOLE_RECORD_INVALID"; return false; }
      Print(FormatRecord(record));
      return true;
     }

   virtual void Flush() {}
   virtual void Shutdown() { m_enabled=false; }
  };

#endif
