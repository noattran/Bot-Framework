#property strict
#property version "8.001"
#property description "NOAT M08-001 Dashboard runtime sandbox"

#include "../../../Include/NOAT/Presentation/Dashboard/NOAT_DashboardCore.mqh"

CNOAT_DashboardCore g_dashboard;
ulong g_ticks=0;
double g_max_pnl=0.0;
double g_max_float_lost=0.0;

void UpdateDashboardData()
  {
   string error="";
   const double bid=SymbolInfoDouble(_Symbol,SYMBOL_BID);
   const double equity=AccountInfoDouble(ACCOUNT_EQUITY);
   const double balance=AccountInfoDouble(ACCOUNT_BALANCE);
   const double floating=equity-balance;
   if(floating>g_max_pnl) g_max_pnl=floating;
   if(floating<g_max_float_lost) g_max_float_lost=floating;

   g_dashboard.UpsertRow("OVERVIEW","status","Framework status","ONLINE",error,clrLime);
   g_dashboard.UpsertRow("OVERVIEW","symbol","Symbol",_Symbol,error);
   g_dashboard.UpsertRow("OVERVIEW","timeframe","Chart timeframe",EnumToString((ENUM_TIMEFRAMES)_Period),error);
   g_dashboard.UpsertRow("OVERVIEW","bid","Bid",DoubleToString(bid,_Digits),error);
   g_dashboard.UpsertRow("OVERVIEW","page","Current page",g_dashboard.GetState().current_page_id,error);

   g_dashboard.UpsertRow("RISK","balance","Balance",DoubleToString(balance,2),error);
   g_dashboard.UpsertRow("RISK","equity","Equity",DoubleToString(equity,2),error);
   g_dashboard.UpsertRow("RISK","floating","Floating PNL",DoubleToString(floating,2),error,(floating>=0.0 ? clrLime : clrTomato));
   g_dashboard.UpsertRow("RISK","positions","Positions",(string)PositionsTotal(),error);

   g_dashboard.UpsertRow("PNL_LOST","max_pnl","Max PNL",DoubleToString(g_max_pnl,2),error,clrLime);
   g_dashboard.UpsertRow("PNL_LOST","max_float_lost","Max Float Lost",DoubleToString(g_max_float_lost,2),error,clrTomato);
   g_dashboard.UpsertRow("PNL_LOST","current_float","Current Float",DoubleToString(floating,2),error,(floating>=0.0 ? clrLime : clrTomato));

   const NOAT_DashboardState state=g_dashboard.GetState();
   g_dashboard.UpsertRow("DEBUG","render_count","Render count",(string)state.render_count,error);
   g_dashboard.UpsertRow("DEBUG","page_changes","Page changes",(string)state.page_change_count,error);
   g_dashboard.UpsertRow("DEBUG","tick_count","Ticks",(string)g_ticks,error);
   g_dashboard.UpsertRow("DEBUG","decision","Decision","WAIT — sandbox only",error,clrYellow);
  }

int OnInit()
  {
   string error="";
   if(!g_dashboard.Initialize(ChartID(),"M08_SANDBOX","NOAT FRAMEWORK • M08 DASHBOARD",error,14,26,470,430))
     {
      Print("M08 dashboard init failed: ",error);
      return INIT_FAILED;
     }
   if(!g_dashboard.RegisterPage("OVERVIEW","OVERVIEW",error)) return INIT_FAILED;
   if(!g_dashboard.RegisterPage("RISK","RISK",error)) return INIT_FAILED;
   if(!g_dashboard.RegisterPage("PNL_LOST","PNL-LOST",error)) return INIT_FAILED;
   if(!g_dashboard.RegisterPage("DEBUG","DEBUG",error)) return INIT_FAILED;
   UpdateDashboardData();
   g_dashboard.Render(true);
   Print("M08-001 DASHBOARD ONLINE pages=",g_dashboard.GetState().page_count);
   return INIT_SUCCEEDED;
  }

void OnTick()
  {
   g_ticks++;
   if(g_ticks%10!=0) return;
   UpdateDashboardData();
   g_dashboard.Render(false);
  }

void OnChartEvent(const int id,const long &lparam,const double &dparam,const string &sparam)
  {
   if(g_dashboard.HandleChartEvent(id,sparam))
      UpdateDashboardData();
  }

void OnDeinit(const int reason)
  {
   Print("M08-001 DASHBOARD OFFLINE reason=",reason,
         " renders=",g_dashboard.GetState().render_count,
         " page_changes=",g_dashboard.GetState().page_change_count);
   g_dashboard.Shutdown();
  }
