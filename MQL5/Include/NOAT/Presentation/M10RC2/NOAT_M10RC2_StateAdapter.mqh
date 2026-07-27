#ifndef __NOAT_M10RC2_STATE_ADAPTER_MQH__
#define __NOAT_M10RC2_STATE_ADAPTER_MQH__

#include "NOAT_M10RC2_Types.mqh"

class CNOAT_M10RC2_StateAdapter
  {
private:
   double m_max_float_lost;
   double m_max_floating_pnl;
   long m_revision;

public:
   CNOAT_M10RC2_StateAdapter(void)
     {
      m_max_float_lost=0.0;
      m_max_floating_pnl=0.0;
      m_revision=0;
     }

   void ResetExtremes(void)
     {
      m_max_float_lost=0.0;
      m_max_floating_pnl=0.0;
      m_revision++;
     }

   bool Capture(SNOAT_M10RC2_Snapshot &s)
     {
      MqlTick tick;
      if(!SymbolInfoTick(_Symbol,tick)) return false;

      s.symbol=_Symbol;
      s.server_time=TimeTradeServer();
      s.bid=tick.bid;
      s.ask=tick.ask;
      s.spread_points=(_Point>0.0 ? (tick.ask-tick.bid)/_Point : 0.0);
      s.balance=AccountInfoDouble(ACCOUNT_BALANCE);
      s.equity=AccountInfoDouble(ACCOUNT_EQUITY);
      s.margin=AccountInfoDouble(ACCOUNT_MARGIN);
      s.free_margin=AccountInfoDouble(ACCOUNT_MARGIN_FREE);
      s.margin_level=AccountInfoDouble(ACCOUNT_MARGIN_LEVEL);

      s.floating_pnl=0.0;
      s.positions=0;
      s.buy_positions=0;
      s.sell_positions=0;
      s.buy_lots=0.0;
      s.sell_lots=0.0;

      for(int i=PositionsTotal()-1;i>=0;i--)
        {
         ulong ticket=PositionGetTicket(i);
         if(ticket==0 || !PositionSelectByTicket(ticket)) continue;
         if(PositionGetString(POSITION_SYMBOL)!=_Symbol) continue;

         long type=PositionGetInteger(POSITION_TYPE);
         double volume=PositionGetDouble(POSITION_VOLUME);
         double pnl=PositionGetDouble(POSITION_PROFIT)+PositionGetDouble(POSITION_SWAP);

         s.positions++;
         s.floating_pnl+=pnl;
         if(type==POSITION_TYPE_BUY)
           {
            s.buy_positions++;
            s.buy_lots+=volume;
           }
         else if(type==POSITION_TYPE_SELL)
           {
            s.sell_positions++;
            s.sell_lots+=volume;
           }
        }

      s.drawdown_money=MathMax(0.0,s.balance-s.equity);
      s.drawdown_percent=(s.balance>0.0 ? s.drawdown_money/s.balance*100.0 : 0.0);

      if(s.floating_pnl<m_max_float_lost) m_max_float_lost=s.floating_pnl;
      if(s.floating_pnl>m_max_floating_pnl) m_max_floating_pnl=s.floating_pnl;
      s.max_float_lost=m_max_float_lost;
      s.max_floating_pnl=m_max_floating_pnl;

      s.spread_gate=(s.spread_points>0.0 ? "PASS" : "WAIT");
      s.margin_gate=(s.free_margin>0.0 ? "PASS" : "BLOCK");
      s.account_gate=(s.equity>0.0 ? "PASS" : "BLOCK");

      if(s.account_gate=="BLOCK")
        {
         s.decision="BLOCK";
         s.reason="ACCOUNT EQUITY INVALID";
        }
      else if(s.margin_gate=="BLOCK")
        {
         s.decision="BLOCK";
         s.reason="NO FREE MARGIN";
        }
      else if(s.spread_gate=="WAIT")
        {
         s.decision="WAIT";
         s.reason="INVALID SPREAD";
        }
      else
        {
         s.decision="PASS";
         s.reason="ALL PRESENTATION INPUT GATES PASS";
        }

      m_revision++;
      s.revision=m_revision;
      return true;
     }
  };

#endif
