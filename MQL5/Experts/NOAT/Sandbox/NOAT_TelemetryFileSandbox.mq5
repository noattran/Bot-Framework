#property strict
#property version "7.002"

#include "../../../Include/NOAT/Infrastructure/Event/NOAT_EventDispatcher.mqh"
#include "../../../Include/NOAT/Infrastructure/Telemetry/NOAT_Logger.mqh"
#include "../../../Include/NOAT/Infrastructure/Telemetry/Sinks/NOAT_ConsoleSink.mqh"
#include "../../../Include/NOAT/Infrastructure/Telemetry/Sinks/NOAT_MemorySink.mqh"
#include "../../../Include/NOAT/Infrastructure/Telemetry/Sinks/NOAT_FileSink.mqh"

input int InpHeartbeatTicks=50;
input ENUM_NOAT_TELEMETRY_LEVEL InpFileMinimumLevel=NOAT_TELEMETRY_TRACE;
input bool InpUseCommonFiles=false;
input int InpFlushEveryRecords=1;

CNOAT_EventDispatcher  g_events;
CNOAT_TelemetryManager g_telemetry;
CNOAT_ConsoleSink      g_console("CONSOLE",NOAT_TELEMETRY_INFO,true);
CNOAT_MemorySink       g_memory("MEMORY",NOAT_TELEMETRY_TRACE);
CNOAT_FileSink         *g_file=NULL;
CNOAT_Logger           g_log;
int                    g_ticks=0;

bool SubscribeEvents(string &error)
  {
   if(!g_telemetry.SubscribeToEvent(g_events,NOAT_EVENT_FRAMEWORK_STARTED,error)) return false;
   if(!g_telemetry.SubscribeToEvent(g_events,NOAT_EVENT_FRAMEWORK_STOPPED,error)) return false;
   if(!g_telemetry.SubscribeToEvent(g_events,NOAT_EVENT_HEARTBEAT,error)) return false;
   return true;
  }

int OnInit()
  {
   string error="";
   if(!g_events.Initialize(error))
     {
      Print("M07-002 Sandbox Event init failed: ",error);
      return INIT_FAILED;
     }
   if(!g_telemetry.Initialize(error))
     {
      Print("M07-002 Sandbox Telemetry init failed: ",error);
      return INIT_FAILED;
     }

   g_file=new CNOAT_FileSink("FILE",InpFileMinimumLevel,"NOAT\\Logs",
                             "Framework",InpUseCommonFiles,InpFlushEveryRecords);
   if(g_file==NULL)
     {
      Print("M07-002 Sandbox FileSink allocation failed");
      return INIT_FAILED;
     }

   if(!g_telemetry.AddSink(g_console,error) ||
      !g_telemetry.AddSink(g_memory,error) ||
      !g_telemetry.AddSink(g_file,error))
     {
      Print("M07-002 Sandbox AddSink failed: ",error);
      return INIT_FAILED;
     }
   if(!g_log.Bind(g_telemetry,"NOAT_TelemetryFileSandbox"))
     {
      Print("M07-002 Sandbox Logger bind failed");
      return INIT_FAILED;
     }
   if(!SubscribeEvents(error))
     {
      Print("M07-002 Sandbox Subscribe failed: ",error);
      return INIT_FAILED;
     }

   g_log.Info("M07-002 SHARED LOGGER ONLINE","FRAMEWORK");
   if(!g_events.Publish(NOAT_EVENT_FRAMEWORK_STARTED,
                        "NOAT_TelemetryFileSandbox",
                        "M07-002 FILE TELEMETRY ONLINE",
                        error,NOAT_EVENT_SEVERITY_INFO,true))
     {
      Print("M07-002 Sandbox start event failed: ",error);
      return INIT_FAILED;
     }
   Print("M07-002 log file: ",g_file.CurrentPath());
   return INIT_SUCCEEDED;
  }

void OnTick()
  {
   g_ticks++;
   if(InpHeartbeatTicks<1 || (g_ticks%InpHeartbeatTicks)!=0) return;

   string error="";
   NOAT_Event event;
   NOAT_CreateEvent(event,NOAT_EVENT_HEARTBEAT,"NOAT_TelemetryFileSandbox",
                    "heartbeat-"+(string)g_ticks,NOAT_EVENT_SEVERITY_INFO,false);
   event.symbol=_Symbol;
   event.long_value_1=g_ticks;
   if(!g_events.Publish(event,error))
      g_log.Error("heartbeat publish failed: "+error,"EVENT");
  }

void OnDeinit(const int reason)
  {
   string error="";
   g_events.Publish(NOAT_EVENT_FRAMEWORK_STOPPED,
                    "NOAT_TelemetryFileSandbox",
                    "M07-002 FILE TELEMETRY OFFLINE",
                    error,NOAT_EVENT_SEVERITY_INFO,false);
   g_log.Info("sandbox shutdown reason="+(string)reason,"FRAMEWORK");
   g_telemetry.Flush();
   g_log.Unbind();
   g_telemetry.Shutdown();
   g_events.Shutdown();
   if(g_file!=NULL)
     {
      delete g_file;
      g_file=NULL;
     }
  }
