#ifndef __NOAT_FRAMEWORK_STATE_ADAPTER_MQH__
#define __NOAT_FRAMEWORK_STATE_ADAPTER_MQH__

#include "NOAT_FrameworkSnapshot.mqh"

struct SNOAT_DashboardState
{
   string symbol;
   double spread_points;
   double atr;
   string trend;

   int buy_count;
   int sell_count;
   double buy_lots;
   double sell_lots;
   double floating_pnl;

   double balance;
   double equity;
   double drawdown_percent;
   double risk_load_percent;
   double max_float_lost;

   int decision_status;
   string decision_text;
   string decision_reason;

   bool trading_enabled;
   bool risk_blocked;

   ulong tick_id;
   datetime timestamp;
};

void NOAT_ResetDashboardState(SNOAT_DashboardState &state)
{
   state.symbol="";
   state.spread_points=0.0;
   state.atr=0.0;
   state.trend="UNKNOWN";
   state.buy_count=0;
   state.sell_count=0;
   state.buy_lots=0.0;
   state.sell_lots=0.0;
   state.floating_pnl=0.0;
   state.balance=0.0;
   state.equity=0.0;
   state.drawdown_percent=0.0;
   state.risk_load_percent=0.0;
   state.max_float_lost=0.0;
   state.decision_status=0;
   state.decision_text="UNKNOWN";
   state.decision_reason="";
   state.trading_enabled=false;
   state.risk_blocked=false;
   state.tick_id=0;
   state.timestamp=0;
}

class CNOAT_FrameworkStateAdapter
{
private:
   bool m_initialized;
   ulong m_adapt_count;
   string m_last_error;

   int MapDecisionStatus(const ENUM_NOAT_ENGINE_DECISION decision)
   {
      switch(decision)
      {
         case NOAT_ENGINE_DECISION_PASS: return 1;
         case NOAT_ENGINE_DECISION_WAIT: return 2;
         case NOAT_ENGINE_DECISION_BLOCK: return 3;
         default: return 0;
      }
   }

   string MapDecisionText(const ENUM_NOAT_ENGINE_DECISION decision)
   {
      switch(decision)
      {
         case NOAT_ENGINE_DECISION_PASS: return "PASS";
         case NOAT_ENGINE_DECISION_WAIT: return "WAIT";
         case NOAT_ENGINE_DECISION_BLOCK: return "BLOCK";
         default: return "UNKNOWN";
      }
   }

public:
   CNOAT_FrameworkStateAdapter(void)
   {
      m_initialized=false;
      m_adapt_count=0;
      m_last_error="";
   }

   bool Initialize(void)
   {
      if(m_initialized)
      {
         m_last_error="StateAdapter is already initialized";
         return false;
      }

      m_initialized=true;
      m_adapt_count=0;
      m_last_error="";
      return true;
   }

   bool Shutdown(void)
   {
      m_initialized=false;
      m_adapt_count=0;
      m_last_error="";
      return true;
   }

   bool Adapt(const SNOAT_FrameworkSnapshot &snapshot,
              SNOAT_DashboardState &state)
   {
      if(!m_initialized)
      {
         m_last_error="StateAdapter is not initialized";
         return false;
      }

      NOAT_ResetDashboardState(state);

      state.symbol=snapshot.market.symbol;
      state.spread_points=snapshot.market.spread_points;
      state.atr=snapshot.market.atr;
      state.trend=snapshot.market.trend;

      state.buy_count=snapshot.positions.buy_count;
      state.sell_count=snapshot.positions.sell_count;
      state.buy_lots=snapshot.positions.buy_lots;
      state.sell_lots=snapshot.positions.sell_lots;
      state.floating_pnl=snapshot.positions.floating_pnl;

      state.balance=snapshot.account.balance;
      state.equity=snapshot.account.equity;
      state.drawdown_percent=snapshot.risk.drawdown_percent;
      state.risk_load_percent=snapshot.risk.risk_load_percent;
      state.max_float_lost=snapshot.risk.max_float_lost;

      state.decision_status=MapDecisionStatus(snapshot.engine.decision);
      state.decision_text=MapDecisionText(snapshot.engine.decision);
      state.decision_reason=snapshot.engine.reason;

      state.trading_enabled=snapshot.engine.trading_enabled;
      state.risk_blocked=snapshot.risk.governor_blocked;

      state.tick_id=snapshot.telemetry.tick_id;
      state.timestamp=snapshot.telemetry.timestamp;

      m_adapt_count++;
      m_last_error="";
      return true;
   }

   ulong AdaptCount(void){ return m_adapt_count; }
   string LastError(void){ return m_last_error; }
};

#endif
