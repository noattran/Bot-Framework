#ifndef __NOAT_STRATEGY_TYPES_MQH__
#define __NOAT_STRATEGY_TYPES_MQH__

#define NOAT_STRATEGY_SCHEMA_VERSION 1
#define NOAT_STRATEGY_MAX_TRACE_ITEMS 16

enum ENUM_NOAT_STRATEGY_DECISION
  {
   NOAT_STRATEGY_DECISION_ALLOW   = 0,
   NOAT_STRATEGY_DECISION_WAIT    = 1,
   NOAT_STRATEGY_DECISION_BLOCK   = 2,
   NOAT_STRATEGY_DECISION_UNKNOWN = 3
  };

enum ENUM_NOAT_STRATEGY_INTENT
  {
   NOAT_STRATEGY_INTENT_NONE   = 0,
   NOAT_STRATEGY_INTENT_OPEN   = 1,
   NOAT_STRATEGY_INTENT_ADD    = 2,
   NOAT_STRATEGY_INTENT_REDUCE = 3,
   NOAT_STRATEGY_INTENT_CLOSE  = 4,
   NOAT_STRATEGY_INTENT_MODIFY = 5
  };

enum ENUM_NOAT_STRATEGY_DIRECTION
  {
   NOAT_STRATEGY_DIRECTION_NONE = 0,
   NOAT_STRATEGY_DIRECTION_BUY  = 1,
   NOAT_STRATEGY_DIRECTION_SELL = 2
  };

enum ENUM_NOAT_STRATEGY_LIFECYCLE
  {
   NOAT_STRATEGY_LIFECYCLE_CREATED     = 0,
   NOAT_STRATEGY_LIFECYCLE_INITIALIZED = 1,
   NOAT_STRATEGY_LIFECYCLE_RUNNING     = 2,
   NOAT_STRATEGY_LIFECYCLE_SUSPENDED   = 3,
   NOAT_STRATEGY_LIFECYCLE_STOPPED     = 4,
   NOAT_STRATEGY_LIFECYCLE_ERROR       = 5
  };

enum ENUM_NOAT_RESET_REASON
  {
   NOAT_RESET_REASON_MANUAL          = 0,
   NOAT_RESET_REASON_SYMBOL_CHANGE   = 1,
   NOAT_RESET_REASON_TIMEFRAME_CHANGE= 2,
   NOAT_RESET_REASON_NEW_SESSION     = 3,
   NOAT_RESET_REASON_FATAL_ERROR     = 4
  };

enum ENUM_NOAT_TRADE_EVENT_TYPE
  {
   NOAT_TRADE_EVENT_UNKNOWN          = 0,
   NOAT_TRADE_EVENT_ORDER_SENT       = 1,
   NOAT_TRADE_EVENT_ORDER_REJECTED   = 2,
   NOAT_TRADE_EVENT_POSITION_OPENED  = 3,
   NOAT_TRADE_EVENT_POSITION_CHANGED = 4,
   NOAT_TRADE_EVENT_POSITION_CLOSED  = 5
  };

string NOAT_StrategyDecisionToString(const ENUM_NOAT_STRATEGY_DECISION value)
  {
   switch(value)
     {
      case NOAT_STRATEGY_DECISION_ALLOW: return "ALLOW";
      case NOAT_STRATEGY_DECISION_WAIT:  return "WAIT";
      case NOAT_STRATEGY_DECISION_BLOCK: return "BLOCK";
      default:                           return "UNKNOWN";
     }
  }

string NOAT_StrategyIntentToString(const ENUM_NOAT_STRATEGY_INTENT value)
  {
   switch(value)
     {
      case NOAT_STRATEGY_INTENT_OPEN:   return "OPEN";
      case NOAT_STRATEGY_INTENT_ADD:    return "ADD";
      case NOAT_STRATEGY_INTENT_REDUCE: return "REDUCE";
      case NOAT_STRATEGY_INTENT_CLOSE:  return "CLOSE";
      case NOAT_STRATEGY_INTENT_MODIFY: return "MODIFY";
      default:                          return "NONE";
     }
  }

string NOAT_StrategyDirectionToString(const ENUM_NOAT_STRATEGY_DIRECTION value)
  {
   switch(value)
     {
      case NOAT_STRATEGY_DIRECTION_BUY:  return "BUY";
      case NOAT_STRATEGY_DIRECTION_SELL: return "SELL";
      default:                           return "NONE";
     }
  }

struct NOAT_StrategyIdentity
  {
   string strategy_id;
   string display_name;
   string family;
   int    api_version;

   void Reset()
     {
      strategy_id="";
      display_name="";
      family="";
      api_version=NOAT_STRATEGY_SCHEMA_VERSION;
     }

   bool IsValid() const
     {
      return StringLen(strategy_id)>0 && api_version>0;
     }
  };

struct NOAT_StrategyInitContext
  {
   string   symbol;
   ENUM_TIMEFRAMES timeframe;
   long     magic_number;
   int      instance_slot;
   bool     live_trading_allowed;
   datetime initialized_at;

   void Reset()
     {
      symbol="";
      timeframe=PERIOD_CURRENT;
      magic_number=0;
      instance_slot=0;
      live_trading_allowed=false;
      initialized_at=0;
     }

   bool IsValid() const
     {
      return StringLen(symbol)>0 && magic_number>=0 && instance_slot>=0;
     }
  };

struct NOAT_StrategyContext
  {
   long     tick_sequence;
   datetime server_time;
   string   symbol;
   ENUM_TIMEFRAMES timeframe;
   double   bid;
   double   ask;
   double   last;
   double   point;
   int      digits;
   int      spread_points;
   bool     market_data_valid;
   bool     trading_session_open;

   void Reset()
     {
      tick_sequence=0;
      server_time=0;
      symbol="";
      timeframe=PERIOD_CURRENT;
      bid=0.0;
      ask=0.0;
      last=0.0;
      point=0.0;
      digits=0;
      spread_points=0;
      market_data_valid=false;
      trading_session_open=false;
     }

   bool IsValid() const
     {
      return market_data_valid && StringLen(symbol)>0 && bid>0.0 && ask>0.0 && ask>=bid && point>0.0;
     }
  };

struct NOAT_StrategyTraceItem
  {
   string node;
   string result;
   string reason;
   double actual_value;
   double limit_value;

   void Reset()
     {
      node="";
      result="";
      reason="";
      actual_value=0.0;
      limit_value=0.0;
     }
  };

struct NOAT_StrategyResult
  {
   int schema_version;
   bool valid;
   ENUM_NOAT_STRATEGY_DECISION decision;
   ENUM_NOAT_STRATEGY_INTENT intent;
   ENUM_NOAT_STRATEGY_DIRECTION direction;
   double requested_volume;
   double requested_price;
   double stop_loss;
   double take_profit;
   string setup_id;
   string basket_id;
   datetime expires_at;
   string reason;
   NOAT_StrategyTraceItem trace[NOAT_STRATEGY_MAX_TRACE_ITEMS];
   int trace_count;

   void Reset()
     {
      schema_version=NOAT_STRATEGY_SCHEMA_VERSION;
      valid=false;
      decision=NOAT_STRATEGY_DECISION_UNKNOWN;
      intent=NOAT_STRATEGY_INTENT_NONE;
      direction=NOAT_STRATEGY_DIRECTION_NONE;
      requested_volume=0.0;
      requested_price=0.0;
      stop_loss=0.0;
      take_profit=0.0;
      setup_id="";
      basket_id="";
      expires_at=0;
      reason="NOT_EVALUATED";
      trace_count=0;
      for(int i=0;i<NOAT_STRATEGY_MAX_TRACE_ITEMS;i++)
         trace[i].Reset();
     }

   bool AddTrace(const string node,
                 const string result,
                 const string reason_text,
                 const double actual_value=0.0,
                 const double limit_value=0.0)
     {
      if(trace_count<0 || trace_count>=NOAT_STRATEGY_MAX_TRACE_ITEMS)
         return false;
      trace[trace_count].node=node;
      trace[trace_count].result=result;
      trace[trace_count].reason=reason_text;
      trace[trace_count].actual_value=actual_value;
      trace[trace_count].limit_value=limit_value;
      trace_count++;
      return true;
     }
  };

struct NOAT_TradeEvent
  {
   ENUM_NOAT_TRADE_EVENT_TYPE type;
   ulong ticket;
   string symbol;
   long magic_number;
   ENUM_NOAT_STRATEGY_DIRECTION direction;
   double volume;
   double price;
   double profit;
   string strategy_id;
   string basket_id;
   string message;
   datetime occurred_at;

   void Reset()
     {
      type=NOAT_TRADE_EVENT_UNKNOWN;
      ticket=0;
      symbol="";
      magic_number=0;
      direction=NOAT_STRATEGY_DIRECTION_NONE;
      volume=0.0;
      price=0.0;
      profit=0.0;
      strategy_id="";
      basket_id="";
      message="";
      occurred_at=0;
     }
  };

#endif
