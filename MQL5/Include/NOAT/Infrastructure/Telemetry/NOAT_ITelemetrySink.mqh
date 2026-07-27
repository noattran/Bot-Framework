#ifndef __NOAT_ITELEMETRY_SINK_MQH__
#define __NOAT_ITELEMETRY_SINK_MQH__

#include "NOAT_TelemetryRecord.mqh"

class INOAT_TelemetrySink
  {
public:
   virtual string SinkId() const=0;
   virtual bool IsEnabled() const=0;
   virtual void SetEnabled(const bool enabled)=0;
   virtual ENUM_NOAT_TELEMETRY_LEVEL MinimumLevel() const=0;
   virtual bool Write(const NOAT_TelemetryRecord &record,string &error)=0;
   virtual void Flush()=0;
   virtual void Shutdown()=0;
  };

#endif
