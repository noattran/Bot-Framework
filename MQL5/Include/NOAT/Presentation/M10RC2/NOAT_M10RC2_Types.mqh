#ifndef __NOAT_M10RC2_TYPES_MQH__
#define __NOAT_M10RC2_TYPES_MQH__

#define NOAT_M10RC2_MAX_COMPONENTS 64
#define NOAT_M10RC2_MAX_NODES      96

enum ENUM_NOAT_M10RC2_PAGE
  {
   NOAT_M10RC2_PAGE_OVERVIEW=0,
   NOAT_M10RC2_PAGE_RISK=1,
   NOAT_M10RC2_PAGE_PNL_LOST=2,
   NOAT_M10RC2_PAGE_DEBUG=3
  };

enum ENUM_NOAT_M10RC2_THEME
  {
   NOAT_M10RC2_THEME_DARK=0,
   NOAT_M10RC2_THEME_LIGHT=1
  };

enum ENUM_NOAT_M10RC2_COMPONENT
  {
   NOAT_M10RC2_COMPONENT_TITLE=0,
   NOAT_M10RC2_COMPONENT_METRIC=1,
   NOAT_M10RC2_COMPONENT_STATUS=2,
   NOAT_M10RC2_COMPONENT_PROGRESS=3,
   NOAT_M10RC2_COMPONENT_TEXT=4
  };

enum ENUM_NOAT_M10RC2_TONE
  {
   NOAT_M10RC2_TONE_NORMAL=0,
   NOAT_M10RC2_TONE_POSITIVE=1,
   NOAT_M10RC2_TONE_WARNING=2,
   NOAT_M10RC2_TONE_NEGATIVE=3,
   NOAT_M10RC2_TONE_ACCENT=4
  };

struct SNOAT_M10RC2_Snapshot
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
   double   margin_level;
   double   max_float_lost;
   double   max_floating_pnl;
   int      positions;
   int      buy_positions;
   int      sell_positions;
   double   buy_lots;
   double   sell_lots;
   string   decision;
   string   reason;
   string   spread_gate;
   string   margin_gate;
   string   account_gate;
   long     revision;
  };

struct SNOAT_M10RC2_Profile
  {
   ulong snapshot_us;
   ulong build_us;
   ulong layout_us;
   ulong render_us;
   ulong total_us;

   ulong avg_render_us;
   ulong peak_render_us;
   ulong frame_interval_us;
   double fps;

   long ticks;
   long build_revision;
   long layout_revision;
   long render_revision;
   long renders;
   long skips;
   double skip_percent;

   long object_creates;
   long object_updates;
   int object_total;
   int object_visible;
   int object_hidden;
   int object_labels;
   int object_panels;
  };

struct SNOAT_M10RC2_Component
  {
   string id;
   ENUM_NOAT_M10RC2_COMPONENT type;
   string caption;
   string value;
   string detail;
   double progress;
   ENUM_NOAT_M10RC2_TONE tone;
   bool visible;
   int x;
   int y;
   int w;
   int h;
  };

struct SNOAT_M10RC2_RenderNode
  {
   string id;
   ENUM_NOAT_M10RC2_COMPONENT type;
   string caption;
   string value;
   string detail;
   double progress;
   ENUM_NOAT_M10RC2_TONE tone;
   bool visible;
   int x;
   int y;
   int w;
   int h;
  };

#endif
