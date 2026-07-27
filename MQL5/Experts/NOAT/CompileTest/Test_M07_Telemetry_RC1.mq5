#property strict
#property version   "7.001"
#property description "NOAT M07-001 Telemetry compile/runtime test"

#include "../../../Include/NOAT/Infrastructure/Telemetry/NOAT_TelemetryManager.mqh"
#include "../../../Include/NOAT/Infrastructure/Telemetry/Sinks/NOAT_ConsoleSink.mqh"
#include "../../../Include/NOAT/Infrastructure/Telemetry/Sinks/NOAT_MemorySink.mqh"

CNOAT_EventDispatcher g_bus;
CNOAT_TelemetryManager g_telemetry;
CNOAT_ConsoleSink g_console("CONSOLE",NOAT_TELEMETRY_INFO,true);
CNOAT_MemorySink g_memory("MEMORY",NOAT_TELEMETRY_TRACE);

int OnInit()
  {
   string error="";

   if(!g_bus.Initialize(error))
     {
      Print("M07-001 FAIL EventBus Initialize: ",error);
      return INIT_FAILED;
     }

   if(!g_telemetry.Initialize(error))
     {
      Print("M07-001 FAIL Telemetry Initialize: ",error);
      return INIT_FAILED;
     }

   if(!g_telemetry.AddSink(&g_console,error) ||
      !g_telemetry.AddSink(&g_memory,error))
     {
      Print("M07-001 FAIL AddSink: ",error);
      return INIT_FAILED;
     }

   if(!g_telemetry.SubscribeToEvent(g_bus,NOAT_EVENT_FRAMEWORK_STARTED,error,-100,true) ||
      !g_telemetry.SubscribeToEvent(g_bus,NOAT_EVENT_HEARTBEAT,error,-100,false) ||
      !g_telemetry.SubscribeToEvent(g_bus,NOAT_EVENT_ERROR,error,-100,false))
     {
      Print("M07-001 FAIL Subscribe: ",error);
      return INIT_FAILED;
     }

   if(!g_telemetry.Log(NOAT_TELEMETRY_INFO,
                       "Test_M07_Telemetry_RC1",
                       "DIRECT TELEMETRY READY",
                       error,
                       "STARTUP"))
     {
      Print("M07-001 FAIL Direct Log: ",error);
      return INIT_FAILED;
     }

   if(!g_bus.Publish(NOAT_EVENT_FRAMEWORK_STARTED,
                     "Test_M07_Telemetry_RC1",
                     "FRAMEWORK ONLINE",
                     error,
                     NOAT_EVENT_SEVERITY_INFO,
                     true))
     {
      Print("M07-001 FAIL Event Publish: ",error);
      return INIT_FAILED;
     }

   NOAT_TelemetryRecord newest;
   if(g_memory.Count()!=2 || !g_memory.GetNewest(0,newest) ||
      newest.kind!=NOAT_TELEMETRY_KIND_EVENT ||
      newest.event_type!=NOAT_EVENT_FRAMEWORK_STARTED)
     {
      Print("M07-001 FAIL MemorySink count=",g_memory.Count(),
            " newest_kind=",NOAT_TelemetryKindToString(newest.kind),
            " event=",NOAT_EventTypeToString(newest.event_type));
      return INIT_FAILED;
     }

   const NOAT_TelemetryState state=g_telemetry.GetState();
   if(state.sink_count!=2 || state.record_count!=2 ||
      state.delivered_count!=4 || state.event_record_count!=1 ||
      state.error_count!=0)
     {
      Print("M07-001 FAIL state sinks=",state.sink_count,
            " records=",state.record_count,
            " delivered=",state.delivered_count,
            " events=",state.event_record_count,
            " errors=",state.error_count);
      return INIT_FAILED;
     }

   Print("M07-001 PASS sinks=",state.sink_count,
         " records=",state.record_count,
         " delivered=",state.delivered_count,
         " events=",state.event_record_count,
         " memory=",g_memory.Count());
   return INIT_SUCCEEDED;
  }

void OnTick() {}

void OnDeinit(const int reason)
  {
   g_bus.UnsubscribeAll(&g_telemetry);
   g_telemetry.Shutdown();
   g_bus.Shutdown();
  }
