#ifndef __NOAT_TELEMETRY_MANAGER_MQH__
#define __NOAT_TELEMETRY_MANAGER_MQH__

#include "NOAT_TelemetrySinkRegistry.mqh"
#include "../Event/NOAT_EventDispatcher.mqh"

struct NOAT_TelemetryState
  {
   bool  initialized;
   bool  enabled;
   int   sink_count;
   ulong record_count;
   ulong delivered_count;
   ulong filtered_count;
   ulong dropped_count;
   ulong error_count;
   ulong event_record_count;
   ulong next_sequence;
   string last_error;

   void Reset()
     {
      initialized=false;
      enabled=true;
      sink_count=0;
      record_count=0;
      delivered_count=0;
      filtered_count=0;
      dropped_count=0;
      error_count=0;
      event_record_count=0;
      next_sequence=0;
      last_error="";
     }
  };

class CNOAT_TelemetryManager : public INOAT_EventListener
  {
private:
   CNOAT_TelemetrySinkRegistry m_registry;
   NOAT_TelemetryState         m_state;

public:
   CNOAT_TelemetryManager()
     {
      m_state.Reset();
     }

   virtual string ListenerId() const { return "NOAT_TELEMETRY_MANAGER"; }

   bool Initialize(string &error)
     {
      error="";
      if(m_state.initialized) { error="TELEMETRY_ALREADY_INITIALIZED"; return false; }
      m_state.initialized=true;
      m_state.enabled=true;
      m_state.last_error="";
      return true;
     }

   void SetEnabled(const bool enabled) { m_state.enabled=enabled; }

   bool AddSink(INOAT_TelemetrySink &sink,string &error)
     {
      if(!m_state.initialized) { error="TELEMETRY_NOT_INITIALIZED"; return false; }
      const bool ok=m_registry.RegisterSink(sink,error);
      m_state.sink_count=m_registry.Count();
      return ok;
     }

   bool AddSink(INOAT_TelemetrySink *sink,string &error)
     {
      if(!m_state.initialized) { error="TELEMETRY_NOT_INITIALIZED"; return false; }
      const bool ok=m_registry.RegisterSink(sink,error);
      m_state.sink_count=m_registry.Count();
      return ok;
     }

   bool RemoveSink(INOAT_TelemetrySink &sink,string &error)
     {
      const bool ok=m_registry.UnregisterSink(sink,error);
      m_state.sink_count=m_registry.Count();
      return ok;
     }

   bool RemoveSink(INOAT_TelemetrySink *sink,string &error)
     {
      const bool ok=m_registry.UnregisterSink(sink,error);
      m_state.sink_count=m_registry.Count();
      return ok;
     }

   bool RemoveSinkById(const string sink_id,string &error)
     {
      const bool ok=m_registry.UnregisterSinkById(sink_id,error);
      m_state.sink_count=m_registry.Count();
      return ok;
     }

   bool Publish(NOAT_TelemetryRecord &record,string &error)
     {
      error="";
      if(!m_state.initialized)
        { error="TELEMETRY_NOT_INITIALIZED"; m_state.error_count++; m_state.last_error=error; return false; }
      if(!m_state.enabled)
        { error="TELEMETRY_DISABLED"; m_state.dropped_count++; m_state.last_error=error; return false; }
      if(!record.IsValid())
        { error="TELEMETRY_RECORD_INVALID"; m_state.error_count++; m_state.last_error=error; return false; }

      record.sequence=++m_state.next_sequence;
      if(record.created_at<=0) record.Stamp();
      m_state.record_count++;

      NOAT_TelemetryBroadcastResult result;
      const bool broadcast_ok=m_registry.Broadcast(record,result);
      m_state.delivered_count+=(ulong)result.delivered;
      m_state.filtered_count+=(ulong)result.filtered;
      m_state.error_count+=(ulong)result.errors;
      m_state.sink_count=m_registry.Count();
      m_state.last_error=result.last_error;
      return broadcast_ok;
     }

   bool Log(const ENUM_NOAT_TELEMETRY_LEVEL level,
            const string source,
            const string message,
            string &error,
            const string category="GENERAL",
            const ENUM_NOAT_TELEMETRY_KIND kind=NOAT_TELEMETRY_KIND_LOG)
     {
      NOAT_TelemetryRecord record;
      NOAT_CreateTelemetryRecord(record,level,kind,source,message,category);
      return Publish(record,error);
     }

   virtual void OnNOATEvent(const NOAT_Event &event)
     {
      NOAT_TelemetryRecord record;
      NOAT_CreateTelemetryFromEvent(record,event);
      if(StringLen(record.message)<=0)
         record.message=NOAT_EventTypeToString(event.type);
      string error="";
      if(Publish(record,error)) m_state.event_record_count++;
     }

   bool SubscribeToEvent(CNOAT_EventDispatcher &dispatcher,
                         const ENUM_NOAT_EVENT_TYPE event_type,
                         string &error,
                         const int priority=-100,
                         const bool replay_sticky=true)
     {
      // `this` is an object reference in MQL5. The dispatcher provides a
      // reference overload that safely obtains the interface pointer.
      return dispatcher.Subscribe(this,event_type,error,priority,replay_sticky);
     }

   void Flush()
     {
      m_registry.Flush();
     }

   void Shutdown()
     {
      m_registry.Shutdown();
      m_state.sink_count=0;
      m_state.enabled=false;
      m_state.initialized=false;
     }

   NOAT_TelemetryState GetState() const { return m_state; }
  };

#endif
