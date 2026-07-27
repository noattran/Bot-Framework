#property strict
#property version   "7.001"
#property description "NOAT M07-001 Telemetry runtime sandbox"

#include "../../../Include/NOAT/Infrastructure/Telemetry/NOAT_TelemetryManager.mqh"
#include "../../../Include/NOAT/Infrastructure/Telemetry/Sinks/NOAT_ConsoleSink.mqh"
#include "../../../Include/NOAT/Infrastructure/Telemetry/Sinks/NOAT_MemorySink.mqh"

CNOAT_EventDispatcher g_bus;
CNOAT_TelemetryManager g_telemetry;
CNOAT_ConsoleSink g_console("CONSOLE",NOAT_TELEMETRY_INFO,true);
CNOAT_MemorySink g_memory("MEMORY",NOAT_TELEMETRY_TRACE);
ulong g_ticks=0;

int OnInit()
  {
   string error="";
   if(!g_bus.Initialize(error)) return INIT_FAILED;
   if(!g_telemetry.Initialize(error)) return INIT_FAILED;
   if(!g_telemetry.AddSink(&g_console,error)) return INIT_FAILED;
   if(!g_telemetry.AddSink(&g_memory,error)) return INIT_FAILED;

   if(!g_telemetry.SubscribeToEvent(g_bus,NOAT_EVENT_FRAMEWORK_STARTED,error,-100,true)) return INIT_FAILED;
   if(!g_telemetry.SubscribeToEvent(g_bus,NOAT_EVENT_HEARTBEAT,error,-100,false)) return INIT_FAILED;
   if(!g_telemetry.SubscribeToEvent(g_bus,NOAT_EVENT_DIAGNOSTIC,error,-100,false)) return INIT_FAILED;
   if(!g_telemetry.SubscribeToEvent(g_bus,NOAT_EVENT_ERROR,error,-100,false)) return INIT_FAILED;

   g_bus.Publish(NOAT_EVENT_FRAMEWORK_STARTED,
                 "NOAT_TelemetrySandbox",
                 "M07-001 TELEMETRY ONLINE",
                 error,
                 NOAT_EVENT_SEVERITY_INFO,
                 true);
   return INIT_SUCCEEDED;
  }

void OnTick()
  {
   g_ticks++;
   if(g_ticks%50!=0) return;

   string error="";
   NOAT_Event event;
   NOAT_CreateEvent(event,
                    NOAT_EVENT_HEARTBEAT,
                    "NOAT_TelemetrySandbox",
                    "heartbeat-"+(string)g_ticks,
                    NOAT_EVENT_SEVERITY_INFO,
                    false);
   event.symbol=_Symbol;
   event.long_value_1=(long)g_ticks;
   event.double_value_1=SymbolInfoDouble(_Symbol,SYMBOL_BID);
   g_bus.Publish(event,error);

   if(g_ticks%250==0)
     {
      const NOAT_TelemetryState state=g_telemetry.GetState();
      g_telemetry.Log(NOAT_TELEMETRY_DEBUG,
                      "NOAT_TelemetrySandbox",
                      "records="+(string)state.record_count+
                      " delivered="+(string)state.delivered_count+
                      " memory="+(string)g_memory.Count(),
                      error,
                      "STATISTICS",
                      NOAT_TELEMETRY_KIND_DIAGNOSTIC);
     }
  }

void OnDeinit(const int reason)
  {
   string error="";
   g_telemetry.Log(NOAT_TELEMETRY_INFO,
                   "NOAT_TelemetrySandbox",
                   "SHUTDOWN reason="+(string)reason,
                   error,
                   "LIFECYCLE");
   g_bus.UnsubscribeAll(&g_telemetry);
   g_telemetry.Flush();
   g_telemetry.Shutdown();
   g_bus.Shutdown();
  }
