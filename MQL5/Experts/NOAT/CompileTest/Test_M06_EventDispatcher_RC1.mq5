#property strict
#property version   "6.001"
#property description "NOAT M06-001 Event Dispatcher compile/runtime test"

#include "../../../Include/NOAT/Infrastructure/Event/NOAT_EventDispatcher.mqh"

class CNOAT_TestEventListener : public INOAT_EventListener
  {
private:
   string m_id;
   int    m_received;
   ulong  m_last_sequence;
   string m_last_message;

public:
   CNOAT_TestEventListener()
     {
      m_id="M06.TEST.LISTENER";
      m_received=0;
      m_last_sequence=0;
      m_last_message="";
     }

   virtual string ListenerId() const
     {
      return m_id;
     }

   virtual void OnNOATEvent(const NOAT_Event &event)
     {
      m_received++;
      m_last_sequence=event.sequence;
      m_last_message=event.message;
      Print("M06-001 received: seq=",event.sequence,
            " type=",NOAT_EventTypeToString(event.type),
            " source=",event.source,
            " message=",event.message);
     }

   int Received() const { return m_received; }
   ulong LastSequence() const { return m_last_sequence; }
   string LastMessage() const { return m_last_message; }
  };

CNOAT_EventDispatcher g_dispatcher;
CNOAT_TestEventListener g_listener;

int OnInit()
  {
   string error="";

   if(!g_dispatcher.Initialize(error))
     {
      Print("M06-001 FAIL Initialize: ",error);
      return INIT_FAILED;
     }

   if(!g_dispatcher.Subscribe(&g_listener,NOAT_EVENT_INTENT_READY,error))
     {
      Print("M06-001 FAIL Subscribe INTENT_READY: ",error);
      return INIT_FAILED;
     }

   if(!g_dispatcher.Subscribe(&g_listener,NOAT_EVENT_ERROR,error))
     {
      Print("M06-001 FAIL Subscribe ERROR: ",error);
      return INIT_FAILED;
     }

   NOAT_Event intent_event;
   NOAT_CreateEvent(intent_event,
                    NOAT_EVENT_INTENT_READY,
                    "Test_M06_EventDispatcher_RC1",
                    "OPEN SELL DEMO");
   intent_event.symbol=_Symbol;
   intent_event.strategy_id="NOAT.DEMO.SANDBOX";
   intent_event.topic="STRATEGY_INTENT";
   intent_event.double_value_1=SymbolInfoDouble(_Symbol,SYMBOL_BID);

   if(!g_dispatcher.Publish(intent_event,error))
     {
      Print("M06-001 FAIL Publish INTENT_READY: ",error);
      return INIT_FAILED;
     }

   if(!g_dispatcher.Publish(NOAT_EVENT_ERROR,
                            "Test_M06_EventDispatcher_RC1",
                            "SYNTHETIC ERROR",
                            error,
                            NOAT_EVENT_SEVERITY_ERROR))
     {
      Print("M06-001 FAIL Publish ERROR: ",error);
      return INIT_FAILED;
     }

   const NOAT_EventDispatcherState state=g_dispatcher.GetState();
   if(g_listener.Received()!=2 ||
      state.publish_count!=2 ||
      state.delivery_count!=2 ||
      state.subscription_count!=2)
     {
      Print("M06-001 FAIL state mismatch. received=",g_listener.Received(),
            " published=",state.publish_count,
            " delivered=",state.delivery_count,
            " subscriptions=",state.subscription_count);
      return INIT_FAILED;
     }

   if(!g_dispatcher.Unsubscribe(&g_listener,NOAT_EVENT_ERROR,error))
     {
      Print("M06-001 FAIL Unsubscribe ERROR: ",error);
      return INIT_FAILED;
     }

   Print("M06-001 PASS: published=",state.publish_count,
         " delivered=",state.delivery_count,
         " last_sequence=",g_listener.LastSequence(),
         " last_message=",g_listener.LastMessage());
   return INIT_SUCCEEDED;
  }

void OnTick()
  {
  }

void OnDeinit(const int reason)
  {
   g_dispatcher.Shutdown();
  }
