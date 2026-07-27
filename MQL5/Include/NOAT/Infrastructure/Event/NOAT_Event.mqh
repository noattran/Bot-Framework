#ifndef __NOAT_EVENT_MQH__
#define __NOAT_EVENT_MQH__

#include "NOAT_EventTypes.mqh"

struct NOAT_Event
  {
   int                      schema_version;
   ulong                    sequence;
   ENUM_NOAT_EVENT_TYPE     type;
   ENUM_NOAT_EVENT_SEVERITY severity;
   datetime                 created_at;
   ulong                    created_at_msc;
   bool                     sticky;

   string                   source;
   string                   symbol;
   string                   strategy_id;
   string                   correlation_id;
   string                   topic;
   string                   message;

   long                     long_value_1;
   long                     long_value_2;
   double                   double_value_1;
   double                   double_value_2;
   bool                     bool_value;

   void Reset()
     {
      schema_version=NOAT_EVENT_SCHEMA_VERSION;
      sequence=0;
      type=NOAT_EVENT_NONE;
      severity=NOAT_EVENT_SEVERITY_INFO;
      created_at=0;
      created_at_msc=0;
      sticky=false;
      source="";
      symbol="";
      strategy_id="";
      correlation_id="";
      topic="";
      message="";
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
      return schema_version==NOAT_EVENT_SCHEMA_VERSION &&
             type!=NOAT_EVENT_NONE &&
             StringLen(source)>0;
     }
  };

void NOAT_CreateEvent(NOAT_Event &event,
                      const ENUM_NOAT_EVENT_TYPE type,
                      const string source,
                      const string message="",
                      const ENUM_NOAT_EVENT_SEVERITY severity=NOAT_EVENT_SEVERITY_INFO,
                      const bool sticky=false)
  {
   event.Reset();
   event.type=type;
   event.source=source;
   event.message=message;
   event.severity=severity;
   event.sticky=sticky;
   event.Stamp();
  }

#endif
