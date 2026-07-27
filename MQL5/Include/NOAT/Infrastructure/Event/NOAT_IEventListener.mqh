#ifndef __NOAT_IEVENT_LISTENER_MQH__
#define __NOAT_IEVENT_LISTENER_MQH__

#include "NOAT_Event.mqh"

class INOAT_EventListener
  {
public:
   virtual string ListenerId() const=0;
   virtual void OnNOATEvent(const NOAT_Event &event)=0;
  };

#endif
