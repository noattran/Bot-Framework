#ifndef __NOAT_ISTRATEGY_MQH__
#define __NOAT_ISTRATEGY_MQH__

#include "NOAT_StrategyTypes.mqh"

class INOATStrategy
  {
public:
   virtual ~INOATStrategy() {}
   virtual NOAT_StrategyIdentity Identity() const=0;
   virtual bool Initialize(const NOAT_StrategyInitContext &context)=0;
   virtual bool Evaluate(const NOAT_StrategyContext &context,NOAT_StrategyResult &result)=0;
   virtual void OnTradeEvent(const NOAT_TradeEvent &event)=0;
   virtual void Reset(const ENUM_NOAT_RESET_REASON reason)=0;
   virtual void Shutdown()=0;
  };

#endif
