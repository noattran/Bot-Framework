#property strict
#property version   "5.001"
#property description "NOAT M05 Strategy Runtime RC1 compile/runtime smoke test"

#include "../../../Include/NOAT/Strategy/NOAT_StrategyRuntime.mqh"

class CNOAT_TestStrategy : public INOATStrategy
  {
private:
   bool m_initialized;
   int  m_trade_event_count;

public:
   CNOAT_TestStrategy()
     {
      m_initialized=false;
      m_trade_event_count=0;
     }

   virtual NOAT_StrategyIdentity Identity() const
     {
      NOAT_StrategyIdentity identity;
      identity.Reset();
      identity.strategy_id="NOAT.TEST.STRATEGY";
      identity.display_name="NOAT Test Strategy";
      identity.family="TEST";
      return identity;
     }

   virtual bool Initialize(const NOAT_StrategyInitContext &context)
     {
      m_initialized=context.IsValid();
      return m_initialized;
     }

   virtual bool Evaluate(const NOAT_StrategyContext &context,NOAT_StrategyResult &result)
     {
      result.Reset();
      if(!m_initialized || !context.IsValid())
         return false;

      result.valid=true;
      result.decision=NOAT_STRATEGY_DECISION_WAIT;
      result.intent=NOAT_STRATEGY_INTENT_NONE;
      result.direction=NOAT_STRATEGY_DIRECTION_NONE;
      result.reason="SMOKE_TEST_WAIT";
      result.AddTrace("TEST","WAIT","SMOKE_TEST_WAIT");
      return true;
     }

   virtual void OnTradeEvent(const NOAT_TradeEvent &event)
     {
      m_trade_event_count++;
     }

   virtual void Reset(const ENUM_NOAT_RESET_REASON reason)
     {
      m_trade_event_count=0;
     }

   virtual void Shutdown()
     {
      m_initialized=false;
     }
  };

CNOAT_StrategyRuntime g_runtime;
CNOAT_TestStrategy    g_strategy;

int OnInit()
  {
   string error="";
   if(!g_runtime.RegisterStrategy(&g_strategy,error))
     {
      Print("M05 FAIL Register: ",error);
      return INIT_FAILED;
     }

   NOAT_StrategyInitContext init_context;
   init_context.Reset();
   init_context.symbol=_Symbol;
   init_context.timeframe=(ENUM_TIMEFRAMES)_Period;
   init_context.magic_number=5001001;
   init_context.instance_slot=1;
   init_context.live_trading_allowed=false;
   init_context.initialized_at=TimeCurrent();

   if(!g_runtime.Initialize(init_context,error))
     {
      Print("M05 FAIL Initialize: ",error);
      return INIT_FAILED;
     }

   if(!g_runtime.Start(error))
     {
      Print("M05 FAIL Start: ",error);
      return INIT_FAILED;
     }

   Print("M05 Strategy Runtime RC1 initialized. Strategies=",g_runtime.StrategyCount());
   return INIT_SUCCEEDED;
  }

void OnTick()
  {
   MqlTick tick;
   if(!SymbolInfoTick(_Symbol,tick))
      return;

   NOAT_StrategyContext context;
   context.Reset();
   context.tick_sequence=(long)GetTickCount64();
   context.server_time=TimeCurrent();
   context.symbol=_Symbol;
   context.timeframe=(ENUM_TIMEFRAMES)_Period;
   context.bid=tick.bid;
   context.ask=tick.ask;
   context.last=tick.last;
   context.point=SymbolInfoDouble(_Symbol,SYMBOL_POINT);
   context.digits=(int)SymbolInfoInteger(_Symbol,SYMBOL_DIGITS);
   context.spread_points=(context.point>0.0 ? (int)MathRound((context.ask-context.bid)/context.point) : 0);
   context.market_data_valid=(context.bid>0.0 && context.ask>0.0);
   context.trading_session_open=true;

   NOAT_StrategyResult result;
   if(g_runtime.Evaluate("NOAT.TEST.STRATEGY",context,result))
      Comment("M05 RC1\nDecision: ",NOAT_StrategyDecisionToString(result.decision),
              "\nIntent: ",NOAT_StrategyIntentToString(result.intent),
              "\nReason: ",result.reason);
   else
      Comment("M05 RC1 runtime blocked\n",result.reason);
  }

void OnDeinit(const int reason)
  {
   g_runtime.Shutdown();
   Comment("");
  }
