#ifndef __NOAT_M10_RENDERER_MQH__
#define __NOAT_M10_RENDERER_MQH__

#include "NOAT_M10_Types.mqh"
#include "NOAT_M10_ObjectManager.mqh"

class CNOAT_M10_Renderer
  {
private:
   CNOAT_M10_ObjectManager m_objects;
   ENUM_NOAT_M10_THEME m_theme;
   int m_x,m_y,m_w,m_h,m_font;
   long m_last_revision;
   ENUM_NOAT_M10_PAGE m_last_page;
   ENUM_NOAT_M10_THEME m_last_theme;
   long m_skips;
   long m_renders;

   color Bg(void) const { return (m_theme==NOAT_M10_THEME_DARK ? C'24,28,36' : C'242,244,248'); }
   color Panel(void) const { return (m_theme==NOAT_M10_THEME_DARK ? C'35,41,52' : clrWhite); }
   color Border(void) const { return (m_theme==NOAT_M10_THEME_DARK ? C'76,88,110' : C'150,160,175'); }
   color Text(void) const { return (m_theme==NOAT_M10_THEME_DARK ? C'225,230,240' : C'30,35,45'); }
   color Muted(void) const { return (m_theme==NOAT_M10_THEME_DARK ? C'155,165,185' : C'90,100,115'); }
   color Accent(void) const { return (m_theme==NOAT_M10_THEME_DARK ? C'69,184,255' : C'0,102,204'); }

   string PageText(const ENUM_NOAT_M10_PAGE page) const
     {
      if(page==NOAT_M10_PAGE_RISK) return "RISK";
      if(page==NOAT_M10_PAGE_PNL_LOST) return "PNL-LOST";
      if(page==NOAT_M10_PAGE_DEBUG) return "DEBUG";
      return "OVERVIEW";
     }

   void Line(const int row,const string key,const string value,const color value_color)
     {
      int yy=m_y+72+row*24;
      m_objects.SetLabel("K"+IntegerToString(row),key,m_x+20,yy,m_font,Muted());
      m_objects.SetLabel("V"+IntegerToString(row),value,m_x+235,yy,m_font,value_color);
     }

   void HideUnused(const int from_row)
     {
      for(int i=from_row;i<14;i++)
        {
         m_objects.SetLabel("K"+IntegerToString(i),"",m_x+20,m_y+72+i*24,m_font,Muted());
         m_objects.SetLabel("V"+IntegerToString(i),"",m_x+235,m_y+72+i*24,m_font,Text());
        }
     }

public:
   void Initialize(const long chart_id,
                   const string prefix,
                   const int x,const int y,
                   const int w,const int h,
                   const int font_size)
     {
      m_objects.Initialize(chart_id,prefix);
      m_theme=NOAT_M10_THEME_DARK;
      m_x=x; m_y=y; m_w=w; m_h=h; m_font=font_size;
      m_last_revision=-1;
      m_last_page=(ENUM_NOAT_M10_PAGE)-1;
      m_last_theme=(ENUM_NOAT_M10_THEME)-1;
      m_skips=0;
      m_renders=0;
     }

   void Shutdown(void) { m_objects.DeleteAll(); }
   long Skips(void) const { return m_skips; }
   long Renders(void) const { return m_renders; }
   long Creates(void) const { return m_objects.Creates(); }
   long Updates(void) const { return m_objects.Updates(); }
   int ObjectCount(void) const { return m_objects.Count(); }

   bool Render(const SNOAT_M10_Snapshot &s,
               const ENUM_NOAT_M10_PAGE page,
               const ENUM_NOAT_M10_THEME theme,
               const SNOAT_M10_Profile &profile,
               const bool force=false)
     {
      if(!force && s.revision==m_last_revision && page==m_last_page && theme==m_last_theme)
        {
         m_skips++;
         return false;
        }

      m_theme=theme;
      m_objects.SetRectangle("BG",m_x,m_y,m_w,m_h,Bg(),Border());
      m_objects.SetRectangle("HEADER",m_x+1,m_y+1,m_w-2,48,Panel(),Border());

      m_objects.SetLabel("TITLE","NOAT PRESENTATION VERIFICATION v1.00",
                         m_x+18,m_y+12,m_font+2,Accent(),"Consolas");
      m_objects.SetLabel("PAGE","["+PageText(page)+"]",
                         m_x+m_w-150,m_y+14,m_font,Accent(),"Consolas");

      int row=0;
      if(page==NOAT_M10_PAGE_OVERVIEW)
        {
         Line(row++,"Symbol",s.symbol,Text());
         Line(row++,"Server time",TimeToString(s.server_time,TIME_DATE|TIME_SECONDS),Text());
         Line(row++,"Bid / Ask",DoubleToString(s.bid,_Digits)+" / "+DoubleToString(s.ask,_Digits),Text());
         Line(row++,"Spread",DoubleToString(s.spread_points,1)+" pts",Text());
         Line(row++,"Balance",DoubleToString(s.balance,2),Text());
         Line(row++,"Equity",DoubleToString(s.equity,2),Text());
         Line(row++,"Floating PNL",DoubleToString(s.floating_pnl,2),(s.floating_pnl>=0?clrLimeGreen:clrTomato));
         Line(row++,"Positions",IntegerToString(s.positions),Text());
         Line(row++,"BUY count / lots",IntegerToString(s.buy_positions)+" / "+DoubleToString(s.buy_lots,2),Text());
         Line(row++,"SELL count / lots",IntegerToString(s.sell_positions)+" / "+DoubleToString(s.sell_lots,2),Text());
        }
      else if(page==NOAT_M10_PAGE_RISK)
        {
         Line(row++,"Equity",DoubleToString(s.equity,2),Text());
         Line(row++,"Margin",DoubleToString(s.margin,2),Text());
         Line(row++,"Free margin",DoubleToString(s.free_margin,2),Text());
         Line(row++,"Drawdown money",DoubleToString(s.drawdown_money,2),(s.drawdown_money>0?clrTomato:clrLimeGreen));
         Line(row++,"Drawdown percent",DoubleToString(s.drawdown_percent,2)+" %",(s.drawdown_percent>10?clrTomato:Text()));
         Line(row++,"Spread points",DoubleToString(s.spread_points,1),Text());
         Line(row++,"Decision",s.decision,(s.decision=="PASS"?clrLimeGreen:(s.decision=="WAIT"?clrGold:clrTomato)));
         Line(row++,"Reason",s.reason,Text());
        }
      else if(page==NOAT_M10_PAGE_PNL_LOST)
        {
         Line(row++,"Current floating PNL",DoubleToString(s.floating_pnl,2),(s.floating_pnl>=0?clrLimeGreen:clrTomato));
         Line(row++,"Max Float Lost",DoubleToString(s.max_float_lost,2),clrTomato);
         Line(row++,"Max Floating PNL",DoubleToString(s.max_floating_pnl,2),clrLimeGreen);
         Line(row++,"Balance",DoubleToString(s.balance,2),Text());
         Line(row++,"Equity",DoubleToString(s.equity,2),Text());
         Line(row++,"BUY exposure",DoubleToString(s.buy_lots,2)+" lots",Text());
         Line(row++,"SELL exposure",DoubleToString(s.sell_lots,2)+" lots",Text());
        }
      else
        {
         Line(row++,"Snapshot revision",(string)s.revision,Text());
         Line(row++,"Tick count",(string)profile.ticks,Text());
         Line(row++,"Render count",(string)profile.renders,Text());
         Line(row++,"Skip count",(string)profile.skips,Text());
         Line(row++,"Skip percent",DoubleToString(profile.skip_percent,2)+" %",Text());
         Line(row++,"Snapshot time",(string)profile.snapshot_us+" us",Text());
         Line(row++,"Render time",(string)profile.render_us+" us",Text());
         Line(row++,"Total update time",(string)profile.total_us+" us",Text());
         Line(row++,"Chart objects",IntegerToString(profile.object_count),Text());
         Line(row++,"Object creates",(string)profile.object_creates,Text());
         Line(row++,"Object updates",(string)profile.object_updates,Text());
         Line(row++,"Theme",(theme==NOAT_M10_THEME_DARK?"DARK":"LIGHT"),Text());
         Line(row++,"Keys","TAB/F1/F2/F3 | T theme | R reset",Accent());
        }

      HideUnused(row);
      m_objects.SetLabel("FOOTER","TAB next page | F1 Overview | F2 Risk | F3 PNL-Lost | F4 Debug | T Theme | R Reset",
                         m_x+18,m_y+m_h-28,m_font-1,Muted(),"Consolas");
      ChartRedraw();
      m_last_revision=s.revision;
      m_last_page=page;
      m_last_theme=theme;
      m_renders++;
      return true;
     }
  };

#endif
