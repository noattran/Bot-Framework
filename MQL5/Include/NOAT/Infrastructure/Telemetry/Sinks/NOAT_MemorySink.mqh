#ifndef __NOAT_MEMORY_SINK_MQH__
#define __NOAT_MEMORY_SINK_MQH__

#include "../NOAT_ITelemetrySink.mqh"

class CNOAT_MemorySink : public INOAT_TelemetrySink
  {
private:
   string                     m_id;
   bool                       m_enabled;
   ENUM_NOAT_TELEMETRY_LEVEL  m_minimum_level;
   NOAT_TelemetryRecord       m_records[NOAT_TELEMETRY_MEMORY_CAPACITY];
   int                        m_head;
   int                        m_count;

public:
   CNOAT_MemorySink(const string id="MEMORY",
                    const ENUM_NOAT_TELEMETRY_LEVEL minimum_level=NOAT_TELEMETRY_TRACE)
     {
      m_id=id;
      m_enabled=true;
      m_minimum_level=minimum_level;
      m_head=0;
      m_count=0;
      for(int i=0;i<NOAT_TELEMETRY_MEMORY_CAPACITY;i++) m_records[i].Reset();
     }

   virtual string SinkId() const { return m_id; }
   virtual bool IsEnabled() const { return m_enabled; }
   virtual void SetEnabled(const bool enabled) { m_enabled=enabled; }
   virtual ENUM_NOAT_TELEMETRY_LEVEL MinimumLevel() const { return m_minimum_level; }

   virtual bool Write(const NOAT_TelemetryRecord &record,string &error)
     {
      error="";
      if(!m_enabled) return true;
      if(record.level<m_minimum_level) return true;
      if(!record.IsValid()) { error="TELEMETRY_MEMORY_RECORD_INVALID"; return false; }
      m_records[m_head]=record;
      m_head=(m_head+1)%NOAT_TELEMETRY_MEMORY_CAPACITY;
      if(m_count<NOAT_TELEMETRY_MEMORY_CAPACITY) m_count++;
      return true;
     }

   bool GetNewest(const int newest_offset,NOAT_TelemetryRecord &record) const
     {
      if(newest_offset<0 || newest_offset>=m_count) return false;
      int index=m_head-1-newest_offset;
      while(index<0) index+=NOAT_TELEMETRY_MEMORY_CAPACITY;
      record=m_records[index];
      return true;
     }

   int Count() const { return m_count; }

   void Clear()
     {
      for(int i=0;i<NOAT_TELEMETRY_MEMORY_CAPACITY;i++) m_records[i].Reset();
      m_head=0;
      m_count=0;
     }

   virtual void Flush() {}
   virtual void Shutdown() { m_enabled=false; }
  };

#endif
