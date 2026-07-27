#property strict
#property version   "6.001"
#property description "NOAT M06 Event Sandbox - no live orders"

#include "../../../Include/NOAT/Infrastructure/Event/NOAT_EventDispatcher.mqh"

class CNOAT_EventConsoleListener : public INOAT_EventListener
  {
private:
   int        m_received;
   NOAT_Event m_last_event;

public:
   CNOAT_EventConsoleListener()
     {
      m_received=0;
      m_last_event.Reset();
     }

   virtual string ListenerId() const
     {
      return "NOAT.EVENT.CONSOLE";
     }

   virtual void OnNOATEvent(const NOAT_Event &event)
     {
      m_received++;
      m_last_event=event;
      Print("M06 Event: #",event.sequence,
            " ",NOAT_EventTypeToString(event.type),
            " [",NOAT_EventSeverityToString(event.severity),"] ",
            event.message);
     }

   int Received() const { return m_received; }
   NOAT_Event LastEvent() const { return m_last_event; }
  };

CNOAT_EventDispatcher    g_event_bus;
CNOAT_EventConsoleListener g_console;
long g_tick_sequence=0;

int OnInit()
  {
   string error="";
   if(!g_event_bus.Initialize(error))
     {
      Print("M06 Event Sandbox initialize failed: ",error);
      return INIT_FAILED;
     }

   if(!g_event_bus.Subscribe(&g_console,NOAT_EVENT_HEARTBEAT,error) ||
      !g_event_bus.Subscribe(&g_console,NOAT_EVENT_INTENT_READY,error) ||
      !g_event_bus.Subscribe(&g_console,NOAT_EVENT_ERROR,error))
     {
      Print("M06 Event Sandbox subscribe failed: ",error);
      return INIT_FAILED;
     }

   if(!g_event_bus.Publish(NOAT_EVENT_FRAMEWORK_STARTED,
                           "NOAT_EventSandbox",
                           "M06-001 Event Infrastructure initialized",
                           error))
      Print("M06 Event Sandbox startup event not delivered: ",error);

   Print("M06-001 Event Sandbox initialized. subscriptions=",
         g_event_bus.SubscriptionCount());
   return INIT_SUCCEEDED;
  }

void OnTick()
  {
   g_tick_sequence++;
   if((g_tick_sequence%50)!=0)
      return;

   string error="";
   NOAT_Event event;
   NOAT_CreateEvent(event,
                    NOAT_EVENT_HEARTBEAT,
                    "NOAT_EventSandbox",
                    StringFormat("heartbeat-%I64d",g_tick_sequence));
   event.symbol=_Symbol;
   event.long_value_1=g_tick_sequence;
   event.double_value_1=SymbolInfoDouble(_Symbol,SYMBOL_BID);
   g_event_bus.Publish(event,error);

   const NOAT_EventDispatcherState state=g_event_bus.GetState();
   const NOAT_Event last_event=g_console.LastEvent();
   Comment("NOAT EVENT SANDBOX - M06-001",
           "\n--------------------------------",
           "\nEnabled: ",state.enabled,
           "\nSubscriptions: ",state.subscription_count,
           "\nPublished: ",state.publish_count,
           "\nDelivered: ",state.delivery_count,
           "\nDropped: ",state.dropped_count,
           "\nErrors: ",state.error_count,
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
                       "NOAT_EventSandbox",
                       "M06-001 Event Infrastructure stopped",
                       error);
   g_event_bus.Shutdown();
   Comment("");
  }
