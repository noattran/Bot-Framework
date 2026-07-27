#ifndef __NOAT_EVENT_DISPATCHER_MQH__
#define __NOAT_EVENT_DISPATCHER_MQH__

#include "NOAT_IEventListener.mqh"

struct NOAT_EventDispatcherState
  {
   bool  initialized;
   bool  enabled;
   int   subscription_count;
   ulong publish_count;
   ulong delivery_count;
   ulong dropped_count;
   ulong error_count;
   ulong sticky_replay_count;
   int   dispatch_depth;
   ENUM_NOAT_EVENT_TYPE last_event_type;
   string last_error;

   int   history_count;
   int   sticky_count;
   ulong total_dispatch_us;
   ulong max_dispatch_us;
   double average_dispatch_us;

   void Reset()
     {
      initialized=false;
      enabled=true;
      subscription_count=0;
      publish_count=0;
      delivery_count=0;
      dropped_count=0;
      error_count=0;
      sticky_replay_count=0;
      dispatch_depth=0;
      last_event_type=NOAT_EVENT_NONE;
      last_error="";
      history_count=0;
      sticky_count=0;
      total_dispatch_us=0;
      max_dispatch_us=0;
      average_dispatch_us=0.0;
     }
  };

class CNOAT_EventDispatcher
  {
private:
   INOAT_EventListener *m_listeners[NOAT_EVENT_MAX_SUBSCRIPTIONS];
   ENUM_NOAT_EVENT_TYPE m_event_types[NOAT_EVENT_MAX_SUBSCRIPTIONS];
   int                  m_priorities[NOAT_EVENT_MAX_SUBSCRIPTIONS];
   bool                 m_active[NOAT_EVENT_MAX_SUBSCRIPTIONS];

   NOAT_Event           m_history[NOAT_EVENT_HISTORY_CAPACITY];
   int                  m_history_head;
   int                  m_history_count;

   NOAT_Event           m_sticky_events[NOAT_EVENT_STICKY_CAPACITY];
   ENUM_NOAT_EVENT_TYPE m_sticky_types[NOAT_EVENT_STICKY_CAPACITY];
   bool                 m_sticky_active[NOAT_EVENT_STICKY_CAPACITY];

   ulong                m_next_sequence;
   NOAT_EventDispatcherState m_state;

   int ClampPriority(const int priority) const
     {
      if(priority<NOAT_EVENT_PRIORITY_MIN) return NOAT_EVENT_PRIORITY_MIN;
      if(priority>NOAT_EVENT_PRIORITY_MAX) return NOAT_EVENT_PRIORITY_MAX;
      return priority;
     }

   void ClearSlot(const int index)
     {
      if(index<0 || index>=NOAT_EVENT_MAX_SUBSCRIPTIONS)
         return;
      m_listeners[index]=NULL;
      m_event_types[index]=NOAT_EVENT_NONE;
      m_priorities[index]=NOAT_EVENT_PRIORITY_DEFAULT;
      m_active[index]=false;
     }

   int FindSubscription(INOAT_EventListener *listener,
                        const ENUM_NOAT_EVENT_TYPE event_type) const
     {
      if(listener==NULL) return -1;
      for(int i=0;i<NOAT_EVENT_MAX_SUBSCRIPTIONS;i++)
        {
         if(!m_active[i]) continue;
         if(m_listeners[i]==listener && m_event_types[i]==event_type) return i;
        }
      return -1;
     }

   int FindFreeSlot() const
     {
      for(int i=0;i<NOAT_EVENT_MAX_SUBSCRIPTIONS;i++)
         if(!m_active[i]) return i;
      return -1;
     }

   int FindStickySlot(const ENUM_NOAT_EVENT_TYPE event_type) const
     {
      for(int i=0;i<NOAT_EVENT_STICKY_CAPACITY;i++)
         if(m_sticky_active[i] && m_sticky_types[i]==event_type) return i;
      return -1;
     }

   int FindFreeStickySlot() const
     {
      for(int i=0;i<NOAT_EVENT_STICKY_CAPACITY;i++)
         if(!m_sticky_active[i]) return i;
      return -1;
     }

   void StoreSticky(const NOAT_Event &event)
     {
      int slot=FindStickySlot(event.type);
      if(slot<0) slot=FindFreeStickySlot();
      if(slot<0)
        {
         // Deterministic replacement: oldest sequence.
         slot=0;
         for(int i=1;i<NOAT_EVENT_STICKY_CAPACITY;i++)
            if(m_sticky_events[i].sequence<m_sticky_events[slot].sequence) slot=i;
        }
      const bool was_active=m_sticky_active[slot];
      m_sticky_events[slot]=event;
      m_sticky_types[slot]=event.type;
      m_sticky_active[slot]=true;
      if(!was_active) m_state.sticky_count++;
     }

   void StoreHistory(const NOAT_Event &event)
     {
      m_history[m_history_head]=event;
      m_history_head=(m_history_head+1)%NOAT_EVENT_HISTORY_CAPACITY;
      if(m_history_count<NOAT_EVENT_HISTORY_CAPACITY) m_history_count++;
      m_state.history_count=m_history_count;
     }

   bool ReplayStickyTo(INOAT_EventListener *listener,
                       const ENUM_NOAT_EVENT_TYPE event_type)
     {
      const int slot=FindStickySlot(event_type);
      if(slot<0 || listener==NULL) return false;
      listener.OnNOATEvent(m_sticky_events[slot]);
      m_state.delivery_count++;
      m_state.sticky_replay_count++;
      return true;
     }

public:
   CNOAT_EventDispatcher()
     {
      m_state.Reset();
      m_next_sequence=0;
      m_history_head=0;
      m_history_count=0;
      for(int i=0;i<NOAT_EVENT_MAX_SUBSCRIPTIONS;i++) ClearSlot(i);
      for(int i=0;i<NOAT_EVENT_HISTORY_CAPACITY;i++) m_history[i].Reset();
      for(int i=0;i<NOAT_EVENT_STICKY_CAPACITY;i++)
        {
         m_sticky_events[i].Reset();
         m_sticky_types[i]=NOAT_EVENT_NONE;
         m_sticky_active[i]=false;
        }
     }

   bool Initialize(string &error)
     {
      error="";
      if(m_state.initialized)
        {
         error="EVENT_DISPATCHER_ALREADY_INITIALIZED";
         return false;
        }
      m_state.initialized=true;
      m_state.enabled=true;
      m_state.last_error="";
      return true;
     }

   void SetEnabled(const bool enabled) { m_state.enabled=enabled; }

   // MQL5 passes `this` as an object reference. This overload keeps the
   // frozen pointer-based API intact while allowing derived listeners to
   // subscribe without unsafe casts.
   bool Subscribe(INOAT_EventListener &listener,
                  const ENUM_NOAT_EVENT_TYPE event_type,
                  string &error,
                  const int priority=NOAT_EVENT_PRIORITY_DEFAULT,
                  const bool replay_sticky=true)
     {
      INOAT_EventListener *listener_ptr=GetPointer(listener);
      return Subscribe(listener_ptr,event_type,error,priority,replay_sticky);
     }

   bool Subscribe(INOAT_EventListener *listener,
                  const ENUM_NOAT_EVENT_TYPE event_type,
                  string &error,
                  const int priority=NOAT_EVENT_PRIORITY_DEFAULT,
                  const bool replay_sticky=true)
     {
      error="";
      if(!m_state.initialized) { error="EVENT_DISPATCHER_NOT_INITIALIZED"; return false; }
      if(listener==NULL) { error="EVENT_LISTENER_NULL"; return false; }
      if(event_type==NOAT_EVENT_NONE) { error="EVENT_TYPE_INVALID"; return false; }
      if(StringLen(listener.ListenerId())<=0) { error="EVENT_LISTENER_ID_EMPTY"; return false; }
      if(FindSubscription(listener,event_type)>=0) { error="EVENT_SUBSCRIPTION_DUPLICATE"; return false; }

      const int slot=FindFreeSlot();
      if(slot<0) { error="EVENT_SUBSCRIPTION_CAPACITY_REACHED"; return false; }

      m_listeners[slot]=listener;
      m_event_types[slot]=event_type;
      m_priorities[slot]=ClampPriority(priority);
      m_active[slot]=true;
      m_state.subscription_count++;

      if(replay_sticky) ReplayStickyTo(listener,event_type);
      return true;
     }

   bool Unsubscribe(INOAT_EventListener *listener,
                    const ENUM_NOAT_EVENT_TYPE event_type,
                    string &error)
     {
      error="";
      const int slot=FindSubscription(listener,event_type);
      if(slot<0) { error="EVENT_SUBSCRIPTION_NOT_FOUND"; return false; }
      ClearSlot(slot);
      if(m_state.subscription_count>0) m_state.subscription_count--;
      return true;
     }

   int UnsubscribeAll(INOAT_EventListener *listener)
     {
      if(listener==NULL) return 0;
      int removed=0;
      for(int i=0;i<NOAT_EVENT_MAX_SUBSCRIPTIONS;i++)
        {
         if(!m_active[i] || m_listeners[i]!=listener) continue;
         ClearSlot(i);
         removed++;
        }
      m_state.subscription_count-=removed;
      if(m_state.subscription_count<0) m_state.subscription_count=0;
      return removed;
     }

   bool Publish(NOAT_Event &event,string &error)
     {
      error="";
      if(!m_state.initialized)
        { error="EVENT_DISPATCHER_NOT_INITIALIZED"; m_state.error_count++; m_state.last_error=error; return false; }
      if(!m_state.enabled)
        { error="EVENT_DISPATCHER_DISABLED"; m_state.dropped_count++; m_state.last_error=error; return false; }
      if(!event.IsValid())
        { error="EVENT_INVALID"; m_state.error_count++; m_state.last_error=error; return false; }
      if(m_state.dispatch_depth>=NOAT_EVENT_MAX_DISPATCH_DEPTH)
        { error="EVENT_MAX_DISPATCH_DEPTH_REACHED"; m_state.dropped_count++; m_state.error_count++; m_state.last_error=error; return false; }

      event.sequence=++m_next_sequence;
      if(event.created_at<=0) event.Stamp();

      m_state.publish_count++;
      m_state.last_event_type=event.type;
      StoreHistory(event);
      if(event.sticky) StoreSticky(event);

      const ulong start_us=GetMicrosecondCount();
      m_state.dispatch_depth++;

      bool visited[NOAT_EVENT_MAX_SUBSCRIPTIONS];
      for(int i=0;i<NOAT_EVENT_MAX_SUBSCRIPTIONS;i++) visited[i]=false;

      int delivered=0;
      for(int pass=0;pass<NOAT_EVENT_MAX_SUBSCRIPTIONS;pass++)
        {
         int selected=-1;
         int selected_priority=NOAT_EVENT_PRIORITY_MIN-1;
         for(int i=0;i<NOAT_EVENT_MAX_SUBSCRIPTIONS;i++)
           {
            if(visited[i] || !m_active[i] || m_event_types[i]!=event.type) continue;
            if(selected<0 || m_priorities[i]>selected_priority)
              {
               selected=i;
               selected_priority=m_priorities[i];
              }
           }
         if(selected<0) break;
         visited[selected]=true;

         INOAT_EventListener *listener=m_listeners[selected];
         if(listener==NULL)
           {
            ClearSlot(selected);
            if(m_state.subscription_count>0) m_state.subscription_count--;
            m_state.error_count++;
            continue;
           }

         listener.OnNOATEvent(event);
         delivered++;
        }

      m_state.dispatch_depth--;
      m_state.delivery_count+=(ulong)delivered;

      const ulong elapsed_us=GetMicrosecondCount()-start_us;
      m_state.total_dispatch_us+=elapsed_us;
      if(elapsed_us>m_state.max_dispatch_us) m_state.max_dispatch_us=elapsed_us;
      if(m_state.publish_count>0)
         m_state.average_dispatch_us=(double)m_state.total_dispatch_us/(double)m_state.publish_count;
      m_state.last_error="";
      return true;
     }

   bool Publish(const ENUM_NOAT_EVENT_TYPE event_type,
                const string source,
                const string message,
                string &error,
                const ENUM_NOAT_EVENT_SEVERITY severity=NOAT_EVENT_SEVERITY_INFO,
                const bool sticky=false)
     {
      NOAT_Event event;
      NOAT_CreateEvent(event,event_type,source,message,severity,sticky);
      return Publish(event,error);
     }

   bool GetHistory(const int newest_offset,NOAT_Event &event) const
     {
      if(newest_offset<0 || newest_offset>=m_history_count) return false;
      int index=m_history_head-1-newest_offset;
      while(index<0) index+=NOAT_EVENT_HISTORY_CAPACITY;
      event=m_history[index];
      return true;
     }

   bool GetSticky(const ENUM_NOAT_EVENT_TYPE event_type,NOAT_Event &event) const
     {
      const int slot=FindStickySlot(event_type);
      if(slot<0) return false;
      event=m_sticky_events[slot];
      return true;
     }

   bool ClearSticky(const ENUM_NOAT_EVENT_TYPE event_type)
     {
      const int slot=FindStickySlot(event_type);
      if(slot<0) return false;
      m_sticky_events[slot].Reset();
      m_sticky_types[slot]=NOAT_EVENT_NONE;
      m_sticky_active[slot]=false;
      if(m_state.sticky_count>0) m_state.sticky_count--;
      return true;
     }

   void ClearHistory()
     {
      for(int i=0;i<NOAT_EVENT_HISTORY_CAPACITY;i++) m_history[i].Reset();
      m_history_head=0;
      m_history_count=0;
      m_state.history_count=0;
     }

   void Shutdown()
     {
      for(int i=0;i<NOAT_EVENT_MAX_SUBSCRIPTIONS;i++) ClearSlot(i);
      m_state.subscription_count=0;
      m_state.enabled=false;
      m_state.initialized=false;
      m_state.dispatch_depth=0;
     }

   int SubscriptionCount() const { return m_state.subscription_count; }
   int HistoryCount() const { return m_history_count; }
   NOAT_EventDispatcherState GetState() const { return m_state; }
  };

#endif
