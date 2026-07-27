#ifndef __NOAT_DEMO_STRATEGY_MQH__
#define __NOAT_DEMO_STRATEGY_MQH__

#include "../NOAT_IStrategy.mqh"

class CNOAT_DemoStrategy : public INOATStrategy
  {
private:
   bool                         m_initialized;
   string                       m_symbol;
   ENUM_TIMEFRAMES              m_timeframe;
   long                         m_evaluation_count;
   long                         m_trade_event_count;
   ENUM_NOAT_STRATEGY_DIRECTION m_next_direction;

public:
   CNOAT_DemoStrategy()
     {
      m_initialized=false;
      m_symbol="";
      m_timeframe=PERIOD_CURRENT;
      m_evaluation_count=0;
      m_trade_event_count=0;
      m_next_direction=NOAT_STRATEGY_DIRECTION_BUY;
     }

   virtual NOAT_StrategyIdentity Identity() const
     {
      NOAT_StrategyIdentity identity;
      identity.Reset();
      identity.strategy_id="NOAT.DEMO.SANDBOX";
      identity.display_name="NOAT Demo Sandbox Strategy";
      identity.family="DEMO";
      identity.api_version=NOAT_STRATEGY_SCHEMA_VERSION;
      return identity;
     }

   virtual bool Initialize(const NOAT_StrategyInitContext &context)
     {
      if(!context.IsValid())
         return false;

      m_symbol=context.symbol;
      m_timeframe=context.timeframe;
      m_evaluation_count=0;
      m_trade_event_count=0;
      m_next_direction=NOAT_STRATEGY_DIRECTION_BUY;
      m_initialized=true;
      return true;
     }

   virtual bool Evaluate(const NOAT_StrategyContext &context,
                         NOAT_StrategyResult &result)
     {
      result.Reset();

      if(!m_initialized || !context.IsValid())
         return false;

      if(context.symbol!=m_symbol || context.timeframe!=m_timeframe)
        {
         result.valid=true;
         result.decision=NOAT_STRATEGY_DECISION_BLOCK;
         result.intent=NOAT_STRATEGY_INTENT_NONE;
         result.direction=NOAT_STRATEGY_DIRECTION_NONE;
         result.reason="DEMO_CONTEXT_SCOPE_MISMATCH";
         result.AddTrace("DEMO_SCOPE","BLOCK",result.reason);
         return true;
        }

      m_evaluation_count++;

      if(!context.trading_session_open)
        {
         result.valid=true;
         result.decision=NOAT_STRATEGY_DECISION_WAIT;
         result.intent=NOAT_STRATEGY_INTENT_NONE;
         result.direction=NOAT_STRATEGY_DIRECTION_NONE;
         result.reason="DEMO_SESSION_CLOSED";
         result.AddTrace("DEMO_SESSION","WAIT",result.reason);
         return true;
        }

      // The sandbox emits one ALLOW intent every 20 evaluations.
      // It never calls any MT5 trading API.
      if((m_evaluation_count%20)!=0)
        {
         result.valid=true;
         result.decision=NOAT_STRATEGY_DECISION_WAIT;
         result.intent=NOAT_STRATEGY_INTENT_NONE;
         result.direction=NOAT_STRATEGY_DIRECTION_NONE;
         result.reason="DEMO_WARMUP_WAIT";
         result.AddTrace("DEMO_CADENCE","WAIT",result.reason,
                         (double)(m_evaluation_count%20),20.0);
         return true;
        }

      result.valid=true;
      result.decision=NOAT_STRATEGY_DECISION_ALLOW;
      result.intent=NOAT_STRATEGY_INTENT_OPEN;
      result.direction=m_next_direction;
      result.requested_volume=0.0; // Risk layer will calculate volume later.
      result.requested_price=(m_next_direction==NOAT_STRATEGY_DIRECTION_BUY ? context.ask : context.bid);
      result.stop_loss=0.0;
      result.take_profit=0.0;
      result.setup_id="DEMO-"+IntegerToString((int)m_evaluation_count);
      result.basket_id="DEMO-SANDBOX";
      result.expires_at=context.server_time+60;
      result.reason="DEMO_EXECUTION_INTENT_READY";
      result.AddTrace("DEMO_CONTEXT","PASS","MARKET_DATA_VALID");
      result.AddTrace("DEMO_CADENCE","PASS","EVALUATION_INTERVAL_REACHED",
                      (double)m_evaluation_count,20.0);
      result.AddTrace("DEMO_OUTPUT","ALLOW",result.reason);

      m_next_direction=(m_next_direction==NOAT_STRATEGY_DIRECTION_BUY
                        ? NOAT_STRATEGY_DIRECTION_SELL
                        : NOAT_STRATEGY_DIRECTION_BUY);
      return true;
     }

   virtual void OnTradeEvent(const NOAT_TradeEvent &event)
     {
      m_trade_event_count++;
     }

   virtual void Reset(const ENUM_NOAT_RESET_REASON reason)
     {
      m_evaluation_count=0;
      m_trade_event_count=0;
      m_next_direction=NOAT_STRATEGY_DIRECTION_BUY;
     }

   virtual void Shutdown()
     {
      m_initialized=false;
      m_symbol="";
      m_timeframe=PERIOD_CURRENT;
     }

   long EvaluationCount() const
     {
      return m_evaluation_count;
     }

   long TradeEventCount() const
     {
      return m_trade_event_count;
     }
  };

#endif
