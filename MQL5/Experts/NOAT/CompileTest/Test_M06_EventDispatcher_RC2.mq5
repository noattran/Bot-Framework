#property strict
#property version   "6.002"
#property description "NOAT M06-002 Event Dispatcher RC2 compile/runtime test"

#include "../../../Include/NOAT/Infrastructure/Event/NOAT_EventDispatcher.mqh"

class CNOAT_RC2Listener : public INOAT_EventListener
  {
private:
   string m_id;
   string m_order_log;
   int    m_received;
   ulong  m_last_sequence;

public:
   CNOAT_RC2Listener(const string id)
     {
      m_id=id;
      m_order_log="";
      m_received=0;
      m_last_sequence=0;
     }

   virtual string ListenerId() const { return m_id; }

   virtual void OnNOATEvent(const NOAT_Event &event)
     {
      m_received++;
      m_last_sequence=event.sequence;
      if(StringLen(m_order_log)>0) m_order_log+="|";
      m_order_log+=m_id;
      Print("M06-002 ",m_id," received #",event.sequence,
            " ",NOAT_EventTypeToString(event.type),
            " sticky=",event.sticky,
            " message=",event.message);
     }

   int Received() const { return m_received; }
   ulong LastSequence() const { return m_last_sequence; }
   string OrderLog() const { return m_order_log; }
   void ResetLog() { m_order_log=""; }
  };

CNOAT_EventDispatcher g_bus;
CNOAT_RC2Listener g_high("HIGH");
CNOAT_RC2Listener g_medium("MEDIUM");
CNOAT_RC2Listener g_low("LOW");
CNOAT_RC2Listener g_late("LATE");

int OnInit()
  {
   string error="";
   if(!g_bus.Initialize(error))
     {
      Print("M06-002 FAIL Initialize: ",error);
      return INIT_FAILED;
     }

   if(!g_bus.Subscribe(&g_low,NOAT_EVENT_INTENT_READY,error,10,false) ||
      !g_bus.Subscribe(&g_high,NOAT_EVENT_INTENT_READY,error,100,false) ||
      !g_bus.Subscribe(&g_medium,NOAT_EVENT_INTENT_READY,error,50,false))
     {
      Print("M06-002 FAIL priority subscribe: ",error);
      return INIT_FAILED;
     }

   NOAT_Event intent;
   NOAT_CreateEvent(intent,NOAT_EVENT_INTENT_READY,
                    "Test_M06_EventDispatcher_RC2","PRIORITY TEST");
   intent.symbol=_Symbol;
   if(!g_bus.Publish(intent,error))
     {
      Print("M06-002 FAIL priority publish: ",error);
      return INIT_FAILED;
     }

   // Publish one sticky lifecycle event before the late listener subscribes.
   if(!g_bus.Publish(NOAT_EVENT_FRAMEWORK_STARTED,
                     "Test_M06_EventDispatcher_RC2",
                     "FRAMEWORK ONLINE",
                     error,
                     NOAT_EVENT_SEVERITY_INFO,
                     true))
     {
      Print("M06-002 FAIL sticky publish: ",error);
      return INIT_FAILED;
     }

   if(!g_bus.Subscribe(&g_late,NOAT_EVENT_FRAMEWORK_STARTED,error,0,true))
     {
      Print("M06-002 FAIL sticky subscribe: ",error);
      return INIT_FAILED;
     }

   NOAT_Event newest;
   NOAT_Event sticky;
   if(!g_bus.GetHistory(0,newest) ||
      newest.type!=NOAT_EVENT_FRAMEWORK_STARTED ||
      !g_bus.GetSticky(NOAT_EVENT_FRAMEWORK_STARTED,sticky) ||
      sticky.message!="FRAMEWORK ONLINE")
     {
      Print("M06-002 FAIL history/sticky read");
      return INIT_FAILED;
     }

   const NOAT_EventDispatcherState state=g_bus.GetState();
   if(g_high.Received()!=1 || g_medium.Received()!=1 || g_low.Received()!=1 ||
      g_late.Received()!=1 || state.publish_count!=2 ||
      state.delivery_count!=4 || state.history_count!=2 ||
      state.sticky_count!=1 || state.sticky_replay_count!=1)
     {
      Print("M06-002 FAIL state mismatch high=",g_high.Received(),
            " medium=",g_medium.Received(),
            " low=",g_low.Received(),
            " late=",g_late.Received(),
            " published=",state.publish_count,
            " delivered=",state.delivery_count,
            " history=",state.history_count,
            " sticky=",state.sticky_count,
            " replay=",state.sticky_replay_count);
      return INIT_FAILED;
     }

   Print("M06-002 PASS: published=",state.publish_count,
         " delivered=",state.delivery_count,
         " history=",state.history_count,
         " sticky=",state.sticky_count,
         " replay=",state.sticky_replay_count,
         " avg_us=",DoubleToString(state.average_dispatch_us,2),
         " max_us=",state.max_dispatch_us);
   return INIT_SUCCEEDED;
  }

void OnTick() {}

void OnDeinit(const int reason)
  {
   g_bus.Shutdown();
  }
