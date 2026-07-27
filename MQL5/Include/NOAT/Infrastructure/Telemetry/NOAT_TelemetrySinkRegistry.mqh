#ifndef __NOAT_TELEMETRY_SINK_REGISTRY_MQH__
#define __NOAT_TELEMETRY_SINK_REGISTRY_MQH__

#include "NOAT_ITelemetrySink.mqh"

struct NOAT_TelemetryBroadcastResult
  {
   int delivered;
   int filtered;
   int errors;
   string last_error;

   void Reset()
     {
      delivered=0;
      filtered=0;
      errors=0;
      last_error="";
     }
  };

// Registry owns no sink. The caller controls sink lifetime.
class CNOAT_TelemetrySinkRegistry
  {
private:
   INOAT_TelemetrySink *m_sinks[NOAT_TELEMETRY_MAX_SINKS];
   bool                 m_active[NOAT_TELEMETRY_MAX_SINKS];
   int                  m_count;

   void ClearSlot(const int index)
     {
      if(index<0 || index>=NOAT_TELEMETRY_MAX_SINKS) return;
      m_sinks[index]=NULL;
      m_active[index]=false;
     }

   int FindSink(INOAT_TelemetrySink *sink) const
     {
      if(sink==NULL) return -1;
      for(int i=0;i<NOAT_TELEMETRY_MAX_SINKS;i++)
         if(m_active[i] && m_sinks[i]==sink) return i;
      return -1;
     }

   int FindSinkById(const string sink_id) const
     {
      if(StringLen(sink_id)<=0) return -1;
      for(int i=0;i<NOAT_TELEMETRY_MAX_SINKS;i++)
        {
         if(!m_active[i] || m_sinks[i]==NULL) continue;
         if(m_sinks[i].SinkId()==sink_id) return i;
        }
      return -1;
     }

   int FindFreeSlot() const
     {
      for(int i=0;i<NOAT_TELEMETRY_MAX_SINKS;i++)
         if(!m_active[i]) return i;
      return -1;
     }

public:
   CNOAT_TelemetrySinkRegistry()
     {
      m_count=0;
      for(int i=0;i<NOAT_TELEMETRY_MAX_SINKS;i++) ClearSlot(i);
     }

   bool RegisterSink(INOAT_TelemetrySink &sink,string &error)
     {
      INOAT_TelemetrySink *sink_ptr=GetPointer(sink);
      return RegisterSink(sink_ptr,error);
     }

   bool RegisterSink(INOAT_TelemetrySink *sink,string &error)
     {
      error="";
      if(sink==NULL) { error="TELEMETRY_SINK_NULL"; return false; }
      const string sink_id=sink.SinkId();
      if(StringLen(sink_id)<=0) { error="TELEMETRY_SINK_ID_EMPTY"; return false; }
      if(FindSink(sink)>=0 || FindSinkById(sink_id)>=0)
        { error="TELEMETRY_SINK_DUPLICATE"; return false; }

      const int slot=FindFreeSlot();
      if(slot<0) { error="TELEMETRY_SINK_CAPACITY_REACHED"; return false; }
      m_sinks[slot]=sink;
      m_active[slot]=true;
      m_count++;
      return true;
     }

   bool UnregisterSink(INOAT_TelemetrySink &sink,string &error)
     {
      INOAT_TelemetrySink *sink_ptr=GetPointer(sink);
      return UnregisterSink(sink_ptr,error);
     }

   bool UnregisterSink(INOAT_TelemetrySink *sink,string &error)
     {
      error="";
      const int slot=FindSink(sink);
      if(slot<0) { error="TELEMETRY_SINK_NOT_FOUND"; return false; }
      ClearSlot(slot);
      if(m_count>0) m_count--;
      return true;
     }

   bool UnregisterSinkById(const string sink_id,string &error)
     {
      error="";
      const int slot=FindSinkById(sink_id);
      if(slot<0) { error="TELEMETRY_SINK_NOT_FOUND"; return false; }
      ClearSlot(slot);
      if(m_count>0) m_count--;
      return true;
     }

   bool Broadcast(const NOAT_TelemetryRecord &record,
                  NOAT_TelemetryBroadcastResult &result)
     {
      result.Reset();
      if(!record.IsValid())
        {
         result.errors=1;
         result.last_error="TELEMETRY_RECORD_INVALID";
         return false;
        }

      for(int i=0;i<NOAT_TELEMETRY_MAX_SINKS;i++)
        {
         if(!m_active[i]) continue;
         INOAT_TelemetrySink *sink=m_sinks[i];
         if(sink==NULL)
           {
            ClearSlot(i);
            if(m_count>0) m_count--;
            result.errors++;
            result.last_error="TELEMETRY_SINK_POINTER_INVALID";
            continue;
           }
         if(!sink.IsEnabled() || record.level<sink.MinimumLevel())
           {
            result.filtered++;
            continue;
           }

         string sink_error="";
         if(!sink.Write(record,sink_error))
           {
            result.errors++;
            result.last_error=sink_error;
            continue;
           }
         result.delivered++;
        }
      return (result.errors==0);
     }

   void Flush()
     {
      for(int i=0;i<NOAT_TELEMETRY_MAX_SINKS;i++)
         if(m_active[i] && m_sinks[i]!=NULL) m_sinks[i].Flush();
     }

   void Shutdown()
     {
      for(int i=0;i<NOAT_TELEMETRY_MAX_SINKS;i++)
        {
         if(m_active[i] && m_sinks[i]!=NULL) m_sinks[i].Shutdown();
         ClearSlot(i);
        }
      m_count=0;
     }

   int Count() const { return m_count; }
   bool Contains(const string sink_id) const { return FindSinkById(sink_id)>=0; }
  };

#endif
