#ifndef __NOAT_M10_TYPES_MQH__
#define __NOAT_M10_TYPES_MQH__

enum ENUM_NOAT_M10_PAGE
  {
   NOAT_M10_PAGE_OVERVIEW=0,
   NOAT_M10_PAGE_RISK=1,
   NOAT_M10_PAGE_PNL_LOST=2,
   NOAT_M10_PAGE_DEBUG=3
  };

enum ENUM_NOAT_M10_THEME
  {
   NOAT_M10_THEME_DARK=0,
   NOAT_M10_THEME_LIGHT=1
  };

struct SNOAT_M10_Snapshot
  {
   string   symbol;
   datetime server_time;
   double   bid;
   double   ask;
   double   spread_points;
   double   balance;
   double   equity;
   double   margin;
   double   free_margin;
   double   floating_pnl;
   double   drawdown_money;
   double   drawdown_percent;
   double   max_float_lost;
   double   max_floating_pnl;
   int      positions;
   int      buy_positions;
   int      sell_positions;
   double   buy_lots;
   double   sell_lots;
   string   decision;
   string   reason;
   long     revision;
  };

struct SNOAT_M10_Profile
  {
   ulong snapshot_us;
   ulong render_us;
   ulong total_us;
   long  ticks;
   long  renders;
   long  skips;
   long  object_creates;
   long  object_updates;
   int   object_count;
   double skip_percent;
  };

#endif
