#property strict
#property version   "6.002"
#property description "NOAT M06-002 EventBus RC2 Sandbox - no live orders"

#include "../../../Include/NOAT/Infrastructure/Event/NOAT_EventDispatcher.mqh"

class CNOAT_EventConsoleRC2 : public INOAT_EventListener
  {
private:
   string     m_id;
   int        m_received;
   NOAT_Event m_last_event;
public:
   CNOAT_EventConsoleRC2(const string id)
     {
      m_id=id;
      m_received=0;
      m_last_event.Reset();
     }
   virtual string ListenerId() const { return m_id; }
   virtual void OnNOATEvent(const NOAT_Event &event)
     {
      m_received++;
      m_last_event=event;
      Print("M06-002 Event: #",event.sequence,
            " ",NOAT_EventTypeToString(event.type),
            " [",NOAT_EventSeverityToString(event.severity),"]",
            " sticky=",event.sticky,
            " ",event.message);
     }
   int Received() const { return m_received; }
   NOAT_Event LastEvent() const { return m_last_event; }
  };

CNOAT_EventDispatcher g_event_bus;
CNOAT_EventConsoleRC2 g_console("NOAT.EVENT.CONSOLE.RC2");
long g_tick_sequence=0;

int OnInit()
  {
   string error="";
   if(!g_event_bus.Initialize(error))
     {
      Print("M06-002 initialize failed: ",error);
      return INIT_FAILED;
     }

   // Sticky startup is published first to prove replay-on-subscribe.
   if(!g_event_bus.Publish(NOAT_EVENT_FRAMEWORK_STARTED,
                           "NOAT_EventSandbox_RC2",
                           "M06-002 EventBus online",
                           error,
                           NOAT_EVENT_SEVERITY_INFO,
                           true))
     {
      Print("M06-002 startup publish failed: ",error);
      return INIT_FAILED;
     }

   if(!g_event_bus.Subscribe(&g_console,NOAT_EVENT_FRAMEWORK_STARTED,error,100,true) ||
      !g_event_bus.Subscribe(&g_console,NOAT_EVENT_HEARTBEAT,error,10,false) ||
      !g_event_bus.Subscribe(&g_console,NOAT_EVENT_ERROR,error,200,false))
     {
      Print("M06-002 subscribe failed: ",error);
      return INIT_FAILED;
     }

   Print("M06-002 Event Sandbox initialized. subscriptions=",
         g_event_bus.SubscriptionCount(),
         " sticky replay received=",g_console.Received());
   return INIT_SUCCEEDED;
  }

void OnTick()
  {
   g_tick_sequence++;
   if((g_tick_sequence%50)!=0) return;

   string error="";
   NOAT_Event event;
   NOAT_CreateEvent(event,NOAT_EVENT_HEARTBEAT,
                    "NOAT_EventSandbox_RC2",
                    StringFormat("heartbeat-%I64d",g_tick_sequence));
   event.symbol=_Symbol;
   event.long_value_1=g_tick_sequence;
   event.double_value_1=SymbolInfoDouble(_Symbol,SYMBOL_BID);
   if(!g_event_bus.Publish(event,error))
      Print("M06-002 heartbeat publish failed: ",error);

   const NOAT_EventDispatcherState state=g_event_bus.GetState();
   const NOAT_Event last_event=g_console.LastEvent();
   Comment("NOAT EVENT SANDBOX - M06-002 RC2",
           "\n--------------------------------",
           "\nEnabled: ",state.enabled,
           "\nSubscriptions: ",state.subscription_count,
           "\nPublished: ",state.publish_count,
           "\nDelivered: ",state.delivery_count,
           "\nDropped: ",state.dropped_count,
           "\nErrors: ",state.error_count,
           "\nHistory: ",state.history_count,"/",NOAT_EVENT_HISTORY_CAPACITY,
           "\nSticky: ",state.sticky_count,
           "\nSticky replay: ",state.sticky_replay_count,
           "\nAvg dispatch: ",DoubleToString(state.average_dispatch_us,2)," us",
           "\nMax dispatch: ",state.max_dispatch_us," us",
           "\nListener received: ",g_console.Received(),
           "\nLast event: ",NOAT_EventTypeToString(last_event.type),
           "\nLast sequence: ",last_event.sequence,
           "\nLast message: ",last_event.message,
           "\n--------------------------------",
           "\nNO LIVE ORDER IS SENT");
  }

void OnDeinit(const int reason)
  {
   string error="";
   g_event_bus.Publish(NOAT_EVENT_FRAMEWORK_STOPPED,
                       "NOAT_EventSandbox_RC2",
                       "M06-002 EventBus stopped",
                       error);
   g_event_bus.Shutdown();
   Comment("");
  }
