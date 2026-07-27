#property strict
#property version   "6.002"
#property description "NOAT M06-002 Event Dispatcher stress test"

#include "../../../Include/NOAT/Infrastructure/Event/NOAT_EventDispatcher.mqh"

class CNOAT_StressListener : public INOAT_EventListener
  {
private:
   ulong m_received;
public:
   CNOAT_StressListener() { m_received=0; }
   virtual string ListenerId() const { return "NOAT.EVENT.STRESS"; }
   virtual void OnNOATEvent(const NOAT_Event &event) { m_received++; }
   ulong Received() const { return m_received; }
  };

input int InpStressEvents=100000;
CNOAT_EventDispatcher g_bus;
CNOAT_StressListener g_listener;

int OnInit()
  {
   string error="";
   if(!g_bus.Initialize(error) ||
      !g_bus.Subscribe(&g_listener,NOAT_EVENT_DIAGNOSTIC,error,0,false))
     {
      Print("M06-002 STRESS FAIL initialize/subscribe: ",error);
      return INIT_FAILED;
     }

   const int count=(InpStressEvents<1 ? 1 : InpStressEvents);
   const ulong started=GetMicrosecondCount();
   for(int i=0;i<count;i++)
     {
      NOAT_Event event;
      NOAT_CreateEvent(event,NOAT_EVENT_DIAGNOSTIC,
                       "Test_M06_EventDispatcher_Stress_RC2","stress");
      event.long_value_1=i;
      if(!g_bus.Publish(event,error))
        {
         Print("M06-002 STRESS FAIL publish i=",i," error=",error);
         return INIT_FAILED;
        }
     }
   const ulong total_us=GetMicrosecondCount()-started;
   const NOAT_EventDispatcherState state=g_bus.GetState();

   if(g_listener.Received()!=(ulong)count || state.publish_count!=(ulong)count)
     {
      Print("M06-002 STRESS FAIL count received=",g_listener.Received(),
            " published=",state.publish_count," expected=",count);
      return INIT_FAILED;
     }

   Print("M06-002 STRESS PASS events=",count,
         " total_us=",total_us,
         " external_avg_us=",DoubleToString((double)total_us/(double)count,3),
         " dispatcher_avg_us=",DoubleToString(state.average_dispatch_us,3),
         " dispatcher_max_us=",state.max_dispatch_us,
         " history=",state.history_count);
   return INIT_SUCCEEDED;
  }

void OnTick() {}
void OnDeinit(const int reason) { g_bus.Shutdown(); }
