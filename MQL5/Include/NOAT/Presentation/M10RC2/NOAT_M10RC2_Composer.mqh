#ifndef __NOAT_M10RC2_COMPOSER_MQH__
#define __NOAT_M10RC2_COMPOSER_MQH__

#include "NOAT_M10RC2_Types.mqh"
#include "NOAT_M10RC2_DSL.mqh"

class CNOAT_M10RC2_Composer
  {
private:
   ENUM_NOAT_M10RC2_TONE PnlTone(const double value) const
     {
      if(value>0.0) return NOAT_M10RC2_TONE_POSITIVE;
      if(value<0.0) return NOAT_M10RC2_TONE_NEGATIVE;
      return NOAT_M10RC2_TONE_NORMAL;
     }

   ENUM_NOAT_M10RC2_TONE GateTone(const string gate) const
     {
      if(gate=="PASS") return NOAT_M10RC2_TONE_POSITIVE;
      if(gate=="WAIT") return NOAT_M10RC2_TONE_WARNING;
      return NOAT_M10RC2_TONE_NEGATIVE;
     }

   string PageName(const ENUM_NOAT_M10RC2_PAGE page) const
     {
      if(page==NOAT_M10RC2_PAGE_RISK) return "RISK";
      if(page==NOAT_M10RC2_PAGE_PNL_LOST) return "PNL-LOST";
      if(page==NOAT_M10RC2_PAGE_DEBUG) return "DEBUG";
      return "OVERVIEW";
     }

public:
   void Compose(CNOAT_M10RC2_DashboardBuilder &b,
                const ENUM_NOAT_M10RC2_PAGE page,
                const ENUM_NOAT_M10RC2_THEME theme,
                const SNOAT_M10RC2_Snapshot &s,
                const SNOAT_M10RC2_Profile &p)
     {
      b.Begin();
      b.Title("title","NOAT PRESENTATION FRAMEWORK RC2",
              PageName(page)+"  |  "+(theme==NOAT_M10RC2_THEME_DARK?"DARK":"LIGHT"));

      if(page==NOAT_M10RC2_PAGE_OVERVIEW)
        {
         b.Metric("symbol","SYMBOL",s.symbol,NOAT_M10RC2_TONE_ACCENT,
                  TimeToString(s.server_time,TIME_DATE|TIME_SECONDS));
         b.Metric("quote","BID / ASK",DoubleToString(s.bid,_Digits)+" / "+DoubleToString(s.ask,_Digits));
         b.Metric("spread","SPREAD",DoubleToString(s.spread_points,1)+" pts",
                  (s.spread_points>0?NOAT_M10RC2_TONE_POSITIVE:NOAT_M10RC2_TONE_WARNING));
         b.Metric("equity","EQUITY",DoubleToString(s.equity,2));
         b.Metric("pnl","FLOATING PNL",DoubleToString(s.floating_pnl,2),PnlTone(s.floating_pnl));
         b.Metric("positions","POSITIONS",IntegerToString(s.positions),
                  NOAT_M10RC2_TONE_NORMAL,
                  "BUY "+IntegerToString(s.buy_positions)+" | SELL "+IntegerToString(s.sell_positions));
         b.Metric("buy","BUY EXPOSURE",DoubleToString(s.buy_lots,2)+" lots");
         b.Metric("sell","SELL EXPOSURE",DoubleToString(s.sell_lots,2)+" lots");
        }
      else if(page==NOAT_M10RC2_PAGE_RISK)
        {
         b.Status("decision","FRAMEWORK DECISION",s.decision,s.reason,GateTone(s.decision));
         b.Status("spread_gate","SPREAD GATE",s.spread_gate,
                  DoubleToString(s.spread_points,1)+" pts",GateTone(s.spread_gate));
         b.Status("margin_gate","MARGIN GATE",s.margin_gate,
                  "Free "+DoubleToString(s.free_margin,2),GateTone(s.margin_gate));
         b.Status("account_gate","ACCOUNT GATE",s.account_gate,
                  "Equity "+DoubleToString(s.equity,2),GateTone(s.account_gate));
         b.Progress("drawdown","DRAWDOWN",DoubleToString(s.drawdown_percent,2)+" %",
                    MathMin(100.0,s.drawdown_percent),
                    (s.drawdown_percent<10?NOAT_M10RC2_TONE_POSITIVE:
                     (s.drawdown_percent<25?NOAT_M10RC2_TONE_WARNING:NOAT_M10RC2_TONE_NEGATIVE)),
                    DoubleToString(s.drawdown_money,2));
         double margin_progress=(s.margin_level<=0.0 ? 100.0 : MathMin(100.0,s.margin_level/10.0));
         b.Progress("margin_level","MARGIN LEVEL",
                    (s.margin_level<=0.0?"N/A":DoubleToString(s.margin_level,1)+" %"),
                    margin_progress,
                    (s.margin_level<=0.0?NOAT_M10RC2_TONE_NORMAL:
                     (s.margin_level>=500?NOAT_M10RC2_TONE_POSITIVE:
                      (s.margin_level>=200?NOAT_M10RC2_TONE_WARNING:NOAT_M10RC2_TONE_NEGATIVE))));
         b.Metric("margin","USED MARGIN",DoubleToString(s.margin,2));
         b.Metric("free_margin","FREE MARGIN",DoubleToString(s.free_margin,2));
        }
      else if(page==NOAT_M10RC2_PAGE_PNL_LOST)
        {
         b.Metric("current_pnl","CURRENT FLOATING",DoubleToString(s.floating_pnl,2),PnlTone(s.floating_pnl));
         b.Metric("max_lost","MAX FLOAT LOST",DoubleToString(s.max_float_lost,2),
                  NOAT_M10RC2_TONE_NEGATIVE,"Since attach/reset");
         b.Metric("max_pnl","MAX FLOATING PNL",DoubleToString(s.max_floating_pnl,2),
                  NOAT_M10RC2_TONE_POSITIVE,"Since attach/reset");
         b.Metric("balance","BALANCE",DoubleToString(s.balance,2));
         b.Metric("equity","EQUITY",DoubleToString(s.equity,2));
         b.Metric("dd_money","DRAWDOWN MONEY",DoubleToString(s.drawdown_money,2),
                  (s.drawdown_money>0?NOAT_M10RC2_TONE_NEGATIVE:NOAT_M10RC2_TONE_POSITIVE));
         b.Metric("buy_exp","BUY LOTS",DoubleToString(s.buy_lots,2));
         b.Metric("sell_exp","SELL LOTS",DoubleToString(s.sell_lots,2));
        }
      else
        {
         b.Status("decision","DECISION",s.decision,s.reason,GateTone(s.decision));
         b.Text("revisions","REVISIONS",
                "S "+IntegerToString((int)s.revision)+
                " | B "+IntegerToString((int)p.build_revision)+
                " | L "+IntegerToString((int)p.layout_revision)+
                " | R "+IntegerToString((int)p.render_revision),
                NOAT_M10RC2_TONE_ACCENT);
         b.Text("timings","PIPELINE TIME",
                "Snap "+IntegerToString((int)p.snapshot_us)+
                " | Build "+IntegerToString((int)p.build_us)+
                " | Layout "+IntegerToString((int)p.layout_us)+
                " | Render "+IntegerToString((int)p.render_us)+" us");
         b.Text("render_stats","RENDER STATS",
                "Avg "+IntegerToString((int)p.avg_render_us)+
                " | Peak "+IntegerToString((int)p.peak_render_us)+
                " | FPS "+DoubleToString(p.fps,1));
         b.Text("dirty","DIRTY / SKIP",
                "Render "+IntegerToString((int)p.renders)+
                " | Skip "+IntegerToString((int)p.skips)+
                " | "+DoubleToString(p.skip_percent,2)+" %");
         b.Text("objects","OBJECT CACHE",
                "Total "+IntegerToString(p.object_total)+
                " | Visible "+IntegerToString(p.object_visible)+
                " | Hidden "+IntegerToString(p.object_hidden));
         b.Text("types","OBJECT TYPES",
                "Labels "+IntegerToString(p.object_labels)+
                " | Panels "+IntegerToString(p.object_panels));
         b.Text("gates","GATE TRACE",
                "Spread "+s.spread_gate+
                " | Margin "+s.margin_gate+
                " | Account "+s.account_gate,
                GateTone(s.decision));
        }
     }
  };

#endif
