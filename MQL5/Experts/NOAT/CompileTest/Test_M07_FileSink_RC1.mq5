#property strict
#property version "7.002"

#include "../../../Include/NOAT/Infrastructure/Telemetry/NOAT_Logger.mqh"
#include "../../../Include/NOAT/Infrastructure/Telemetry/Sinks/NOAT_ConsoleSink.mqh"
#include "../../../Include/NOAT/Infrastructure/Telemetry/Sinks/NOAT_MemorySink.mqh"
#include "../../../Include/NOAT/Infrastructure/Telemetry/Sinks/NOAT_FileSink.mqh"

CNOAT_TelemetryManager g_telemetry;
CNOAT_ConsoleSink      g_console("CONSOLE",NOAT_TELEMETRY_INFO,true);
CNOAT_MemorySink       g_memory("MEMORY",NOAT_TELEMETRY_TRACE);
CNOAT_FileSink         g_file("FILE",NOAT_TELEMETRY_TRACE,"NOAT\\Logs","Framework",false,1);
CNOAT_Logger           g_log;

int OnInit()
  {
   string error="";
   if(!g_telemetry.Initialize(error))
     {
      Print("M07-002 TEST FAIL Initialize: ",error);
      return INIT_FAILED;
     }
   if(!g_telemetry.AddSink(g_console,error))
     {
      Print("M07-002 TEST FAIL Console: ",error);
      return INIT_FAILED;
     }
   if(!g_telemetry.AddSink(g_memory,error))
     {
      Print("M07-002 TEST FAIL Memory: ",error);
      return INIT_FAILED;
     }
   if(!g_telemetry.AddSink(g_file,error))
     {
      Print("M07-002 TEST FAIL File: ",error);
      return INIT_FAILED;
     }
   if(!g_log.Bind(g_telemetry,"Test_M07_FileSink_RC1"))
     {
      Print("M07-002 TEST FAIL Logger bind");
      return INIT_FAILED;
     }

   if(!g_log.Info("SINK REGISTRY + FILE SINK ONLINE","FRAMEWORK"))
     {
      Print("M07-002 TEST FAIL Info: ",g_log.LastError());
      return INIT_FAILED;
     }
   if(!g_log.Debug("debug record for memory and file","DIAGNOSTIC"))
     {
      Print("M07-002 TEST FAIL Debug: ",g_log.LastError());
      return INIT_FAILED;
     }

   const NOAT_TelemetryState state=g_telemetry.GetState();
   if(state.sink_count!=3 || state.record_count!=2 || g_memory.Count()!=2)
     {
      Print("M07-002 TEST FAIL state sinks=",state.sink_count,
            " records=",state.record_count," memory=",g_memory.Count());
      return INIT_FAILED;
     }

   g_telemetry.Flush();
   Print("M07-002 COMPILE/RUNTIME TEST PASS file=",g_file.CurrentPath());
   return INIT_SUCCEEDED;
  }

void OnDeinit(const int reason)
  {
   g_log.Unbind();
   g_telemetry.Shutdown();
  }

void OnTick() {}
