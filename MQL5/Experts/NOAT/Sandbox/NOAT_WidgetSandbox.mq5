#property strict
#property version "8.002"
#property description "NOAT M08-002 Widget Framework runtime sandbox"

#include "../../../Include/NOAT/Presentation/Dashboard/Widgets/NOAT_WidgetPanel.mqh"

CNOAT_WidgetPanel g_panel;
ulong g_ticks=0;
double g_max_float_lost=0.0;

void UpdateWidgets()
  {
   string error="";  
   const double bid=SymbolInfoDouble(_Symbol,SYMBOL_BID);
   const double ask=SymbolInfoDouble(_Symbol,SYMBOL_ASK);
   const double point=SymbolInfoDouble(_Symbol,SYMBOL_POINT);
   const double spread=(point>0.0 ? (ask-bid)/point : 0.0);
   const double balance=AccountInfoDouble(ACCOUNT_BALANCE);
   const double equity=AccountInfoDouble(ACCOUNT_EQUITY);
   const double floating=equity-balance;
   if(floating<g_max_float_lost) g_max_float_lost=floating;

   g_panel.AddSection("market_section","MARKET",error);
   g_panel.AddValue("symbol","Symbol",_Symbol,error);
   g_panel.AddValue("timeframe","Timeframe",EnumToString((ENUM_TIMEFRAMES)_Period),error);
   g_panel.AddValue("bid","Bid",DoubleToString(bid,_Digits),error);
   g_panel.AddValue("spread","Spread",DoubleToString(spread,1)+" pts",error,(spread<=30.0 ? clrLime : clrTomato));
   g_panel.AddStatus("market_status","Market data","ONLINE",error,clrLime);

   g_panel.AddSeparator("separator_risk",error);
   g_panel.AddSection("risk_section","RISK / PNL",error);
   g_panel.AddValue("balance","Balance",DoubleToString(balance,2),error);
   g_panel.AddValue("equity","Equity",DoubleToString(equity,2),error);
   g_panel.AddValue("floating","Floating PNL",DoubleToString(floating,2),error,(floating>=0.0 ? clrLime : clrTomato));
   g_panel.AddValue("max_float_lost","Max Float Lost",DoubleToString(g_max_float_lost,2),error,clrTomato);

   g_panel.AddSeparator("separator_debug",error);
   g_panel.AddSection("debug_section","DEBUG",error);
   g_panel.AddStatus("decision","Decision","WAIT",error,clrYellow);
   g_panel.AddValue("reason","Reason","Widget sandbox",error,C'230,230,230');
   g_panel.AddValue("ticks","Tick count",(string)g_ticks,error);
  }

int OnInit()
  {
   string error="";
   if(!g_panel.Initialize(ChartID(),"M08_WIDGET_SANDBOX","NOAT FRAMEWORK • M08 WIDGETS",error,14,26,490,520))
     {
      Print("M08-002 widget init failed: ",error);
      return INIT_FAILED;
     }
   UpdateWidgets();
   if(!g_panel.Render(true)) return INIT_FAILED;
   Print("M08-002 WIDGET FRAMEWORK ONLINE widgets=",g_panel.WidgetCount());
   return INIT_SUCCEEDED;
  }

void OnTick()
  {
   g_ticks++;
   if(g_ticks%10!=0) return;
   UpdateWidgets();
   g_panel.Render(false);
  }

void OnDeinit(const int reason)
  {
   const NOAT_WidgetRenderStats stats=g_panel.GetRenderStats();
   Print("M08-002 WIDGET FRAMEWORK OFFLINE reason=",reason,
         " renders=",stats.render_calls,
         " created=",stats.objects_created,
         " updated=",stats.objects_updated,
         " visible=",stats.visible_widgets);
   g_panel.Shutdown();
  }
