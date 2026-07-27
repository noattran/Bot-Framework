#ifndef __NOAT_TELEMETRY_RECORD_MQH__
#define __NOAT_TELEMETRY_RECORD_MQH__

#include "NOAT_TelemetryTypes.mqh"
#include "../Event/NOAT_Event.mqh"

struct NOAT_TelemetryRecord
  {
   int                       schema_version;
   ulong                     sequence;
   datetime                  created_at;
   ulong                     created_at_msc;
   ENUM_NOAT_TELEMETRY_LEVEL level;
   ENUM_NOAT_TELEMETRY_KIND  kind;

   string                    source;
   string                    category;
   string                    message;
   string                    symbol;
   string                    strategy_id;
   string                    correlation_id;

   ENUM_NOAT_EVENT_TYPE      event_type;
   ulong                     event_sequence;

   long                      long_value_1;
   long                      long_value_2;
   double                    double_value_1;
   double                    double_value_2;
   bool                      bool_value;

   void Reset()
     {
      schema_version=NOAT_TELEMETRY_SCHEMA_VERSION;
      sequence=0;
      created_at=0;
      created_at_msc=0;
      level=NOAT_TELEMETRY_INFO;
      kind=NOAT_TELEMETRY_KIND_LOG;
      source="";
      category="";
      message="";
      symbol="";
      strategy_id="";
      correlation_id="";
      event_type=NOAT_EVENT_NONE;
      event_sequence=0;
      long_value_1=0;
      long_value_2=0;
      double_value_1=0.0;
      double_value_2=0.0;
      bool_value=false;
     }

   void Stamp()
     {
      created_at=TimeCurrent();
      created_at_msc=(ulong)GetTickCount64();
     }

   bool IsValid() const
     {
      return schema_version==NOAT_TELEMETRY_SCHEMA_VERSION &&
             StringLen(source)>0 &&
             StringLen(message)>0;
     }
  };

ENUM_NOAT_TELEMETRY_LEVEL NOAT_EventSeverityToTelemetryLevel(const ENUM_NOAT_EVENT_SEVERITY value)
  {
   switch(value)
     {
      case NOAT_EVENT_SEVERITY_TRACE:   return NOAT_TELEMETRY_TRACE;
      case NOAT_EVENT_SEVERITY_INFO:    return NOAT_TELEMETRY_INFO;
      case NOAT_EVENT_SEVERITY_WARNING: return NOAT_TELEMETRY_WARNING;
      case NOAT_EVENT_SEVERITY_ERROR:   return NOAT_TELEMETRY_ERROR;
      case NOAT_EVENT_SEVERITY_FATAL:   return NOAT_TELEMETRY_FATAL;
     }
   return NOAT_TELEMETRY_INFO;
  }

void NOAT_CreateTelemetryRecord(NOAT_TelemetryRecord &record,
                                const ENUM_NOAT_TELEMETRY_LEVEL level,
                                const ENUM_NOAT_TELEMETRY_KIND kind,
                                const string source,
                                const string message,
                                const string category="")
  {
   record.Reset();
   record.level=level;
   record.kind=kind;
   record.source=source;
   record.message=message;
   record.category=category;
   record.Stamp();
  }

void NOAT_CreateTelemetryFromEvent(NOAT_TelemetryRecord &record,
                                   const NOAT_Event &event)
  {
   record.Reset();
   record.level=NOAT_EventSeverityToTelemetryLevel(event.severity);
   record.kind=NOAT_TELEMETRY_KIND_EVENT;
   record.source=event.source;
   record.category=NOAT_EventTypeToString(event.type);
   record.message=event.message;
   record.symbol=event.symbol;
   record.strategy_id=event.strategy_id;
   record.correlation_id=event.correlation_id;
   record.event_type=event.type;
   record.event_sequence=event.sequence;
   record.long_value_1=event.long_value_1;
   record.long_value_2=event.long_value_2;
   record.double_value_1=event.double_value_1;
   record.double_value_2=event.double_value_2;
   record.bool_value=event.bool_value;
   record.created_at=event.created_at;
   record.created_at_msc=event.created_at_msc;
   if(record.created_at<=0) record.Stamp();
  }

#endif
