#property strict
#property version   "5.002"
#property description "NOAT M05 Strategy Sandbox - no live orders"

#include "../../../Include/NOAT/Strategy/NOAT_StrategyRuntime.mqh"
#include "../../../Include/NOAT/Strategy/Demo/NOAT_DemoStrategy.mqh"

input long InpMagicNumber = 5002001;
input int  InpInstanceSlot = 1;

CNOAT_StrategyRuntime g_runtime;
CNOAT_DemoStrategy    g_strategy;
long                  g_tick_sequence=0;
ulong                 g_last_runtime_us=0;

string LifecycleToString(const ENUM_NOAT_STRATEGY_LIFECYCLE lifecycle)
  {
   switch(lifecycle)
     {
      case NOAT_STRATEGY_LIFECYCLE_CREATED:     return "CREATED";
      case NOAT_STRATEGY_LIFECYCLE_INITIALIZED: return "INITIALIZED";
      case NOAT_STRATEGY_LIFECYCLE_RUNNING:     return "RUNNING";
      case NOAT_STRATEGY_LIFECYCLE_SUSPENDED:   return "SUSPENDED";
      case NOAT_STRATEGY_LIFECYCLE_STOPPED:     return "STOPPED";
      case NOAT_STRATEGY_LIFECYCLE_ERROR:       return "ERROR";
     }
   return "UNKNOWN";
  }

bool BuildContext(NOAT_StrategyContext &context)
  {
   context.Reset();

   MqlTick tick;
   if(!SymbolInfoTick(_Symbol,tick))
      return false;

   context.tick_sequence=++g_tick_sequence;
   context.server_time=TimeCurrent();
   context.symbol=_Symbol;
   context.timeframe=(ENUM_TIMEFRAMES)_Period;
   context.bid=tick.bid;
   context.ask=tick.ask;
   context.last=tick.last;
   context.point=SymbolInfoDouble(_Symbol,SYMBOL_POINT);
   context.digits=(int)SymbolInfoInteger(_Symbol,SYMBOL_DIGITS);
   context.spread_points=(context.point>0.0
                          ? (int)MathRound((context.ask-context.bid)/context.point)
                          : 0);
   context.market_data_valid=(context.bid>0.0 &&
                              context.ask>0.0 &&
                              context.ask>=context.bid &&
                              context.point>0.0);
   context.trading_session_open=true;
   return context.IsValid();
  }

void RenderSandbox(const NOAT_StrategyResult &result)
  {
   const NOAT_StrategyRuntimeState state=g_runtime.GetState();
   string trace_text="";

   for(int i=0;i<result.trace_count;i++)
     {
      trace_text+=StringFormat("\n  %02d. %s | %s | %s",
                              i+1,
                              result.trace[i].node,
                              result.trace[i].result,
                              result.trace[i].reason);
     }

   Comment("NOAT STRATEGY SANDBOX - M05-002",
           "\n--------------------------------",
           "\nStrategy: ",state.active_strategy_id,
           "\nLifecycle: ",LifecycleToString(state.lifecycle),
           "\nRegistered: ",g_runtime.StrategyCount(),
           "\nEvaluations: ",state.evaluation_count,
           "\nErrors: ",state.error_count,
           "\nDecision: ",NOAT_StrategyDecisionToString(result.decision),
           "\nIntent: ",NOAT_StrategyIntentToString(result.intent),
           "\nDirection: ",NOAT_StrategyDirectionToString(result.direction),
           "\nPrice: ",DoubleToString(result.requested_price,_Digits),
           "\nReason: ",result.reason,
           "\nRuntime: ",g_last_runtime_us," us",
           "\nTick: ",g_tick_sequence,
           "\nTrace:",trace_text,
           "\n--------------------------------",
           "\nNO LIVE ORDER IS SENT");
  }

int OnInit()
  {
   string error="";

   if(!g_runtime.RegisterStrategy(&g_strategy,error))
     {
      Print("M05-002 FAIL RegisterStrategy: ",error);
      return INIT_FAILED;
     }

   NOAT_StrategyInitContext init_context;
   init_context.Reset();
   init_context.symbol=_Symbol;
   init_context.timeframe=(ENUM_TIMEFRAMES)_Period;
   init_context.magic_number=InpMagicNumber;
   init_context.instance_slot=InpInstanceSlot;
   init_context.live_trading_allowed=false;
   init_context.initialized_at=TimeCurrent();

   if(!g_runtime.Initialize(init_context,error))
     {
      Print("M05-002 FAIL Initialize: ",error);
      return INIT_FAILED;
     }

   if(!g_runtime.Start(error))
     {
      Print("M05-002 FAIL Start: ",error);
      return INIT_FAILED;
     }

   Print("M05-002 Strategy Sandbox initialized. Strategy count=",
         g_runtime.StrategyCount());
   return INIT_SUCCEEDED;
  }

void OnTick()
  {
   NOAT_StrategyContext context;
   if(!BuildContext(context))
      return;

   NOAT_StrategyResult result;
   const ulong started_at=GetMicrosecondCount();
   const bool evaluated=g_runtime.Evaluate("NOAT.DEMO.SANDBOX",context,result);
   g_last_runtime_us=GetMicrosecondCount()-started_at;

   RenderSandbox(result);

   if(!evaluated)
      Print("M05-002 Runtime blocked: ",result.reason);
   else if(result.decision==NOAT_STRATEGY_DECISION_ALLOW)
      Print("M05-002 Intent ready: ",
            NOAT_StrategyIntentToString(result.intent)," ",
            NOAT_StrategyDirectionToString(result.direction),
            " price=",DoubleToString(result.requested_price,_Digits),
            " setup=",result.setup_id);
  }

void OnDeinit(const int reason)
  {
   g_runtime.Shutdown();
   Comment("");
  }
