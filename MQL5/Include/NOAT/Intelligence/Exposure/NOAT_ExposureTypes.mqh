#ifndef __NOAT_EXPOSURE_TYPES_MQH__
#define __NOAT_EXPOSURE_TYPES_MQH__

#define NOAT_EXPOSURE_INTELLIGENCE_SCHEMA_VERSION 1

enum ENUM_NOAT_EXPOSURE_STAGE
  {
   NOAT_EXPOSURE_STAGE_LOW      = 0,
   NOAT_EXPOSURE_STAGE_MODERATE = 1,
   NOAT_EXPOSURE_STAGE_HIGH     = 2,
   NOAT_EXPOSURE_STAGE_DANGER   = 3,
   NOAT_EXPOSURE_STAGE_CRITICAL = 4,
   NOAT_EXPOSURE_STAGE_UNKNOWN  = 5
  };

enum ENUM_NOAT_EXPOSURE_COMPONENT
  {
   NOAT_EXPOSURE_COMPONENT_NONE          = 0,
   NOAT_EXPOSURE_COMPONENT_GROSS_LOT     = 1,
   NOAT_EXPOSURE_COMPONENT_NET_LOT       = 2,
   NOAT_EXPOSURE_COMPONENT_IMBALANCE     = 3,
   NOAT_EXPOSURE_COMPONENT_CONCENTRATION = 4,
   NOAT_EXPOSURE_COMPONENT_POSITION_COUNT= 5
  };

string NOAT_ExposureStageToString(const ENUM_NOAT_EXPOSURE_STAGE stage)
  {
   switch(stage)
     {
      case NOAT_EXPOSURE_STAGE_LOW:      return "LOW";
      case NOAT_EXPOSURE_STAGE_MODERATE: return "MODERATE";
      case NOAT_EXPOSURE_STAGE_HIGH:     return "HIGH";
      case NOAT_EXPOSURE_STAGE_DANGER:   return "DANGER";
      case NOAT_EXPOSURE_STAGE_CRITICAL: return "CRITICAL";
      default:                           return "UNKNOWN";
     }
  }

string NOAT_ExposureComponentToString(const ENUM_NOAT_EXPOSURE_COMPONENT component)
  {
   switch(component)
     {
      case NOAT_EXPOSURE_COMPONENT_GROSS_LOT:      return "GROSS_LOT";
      case NOAT_EXPOSURE_COMPONENT_NET_LOT:        return "NET_LOT";
      case NOAT_EXPOSURE_COMPONENT_IMBALANCE:      return "IMBALANCE";
      case NOAT_EXPOSURE_COMPONENT_CONCENTRATION:  return "CONCENTRATION";
      case NOAT_EXPOSURE_COMPONENT_POSITION_COUNT: return "POSITION_COUNT";
      default:                                      return "NONE";
     }
  }

struct NOAT_ExposurePosition
  {
   string symbol;
   long   magic;
   ENUM_POSITION_TYPE type;
   double volume;
   double profit;
  };

struct NOAT_ExposureSnapshot
  {
   NOAT_ExposurePosition positions[];

   void Reset()
     {
      ArrayResize(positions,0);
     }
  };

struct NOAT_SymbolExposure
  {
   string symbol;
   int    total_positions;
   int    buy_positions;
   int    sell_positions;
   double buy_lot;
   double sell_lot;
   double gross_lot;
   double net_lot;
   double floating_pnl;
  };

struct NOAT_MagicExposure
  {
   long   magic;
   int    total_positions;
   double buy_lot;
   double sell_lot;
   double gross_lot;
   double net_lot;
   double floating_pnl;
  };

struct NOAT_ExposurePolicy
  {
   double weight_gross_lot;
   double weight_net_lot;
   double weight_imbalance;
   double weight_concentration;
   double weight_position_count;

   double gross_lot_moderate;
   double gross_lot_high;
   double gross_lot_danger;
   double gross_lot_critical;

   double net_lot_moderate;
   double net_lot_high;
   double net_lot_danger;
   double net_lot_critical;

   double imbalance_moderate;
   double imbalance_high;
   double imbalance_danger;
   double imbalance_critical;

   double concentration_moderate;
   double concentration_high;
   double concentration_danger;
   double concentration_critical;

   double position_count_moderate;
   double position_count_high;
   double position_count_danger;
   double position_count_critical;

   void SetDefaults()
     {
      weight_gross_lot      = 0.25;
      weight_net_lot        = 0.20;
      weight_imbalance      = 0.20;
      weight_concentration  = 0.20;
      weight_position_count = 0.15;

      gross_lot_moderate = 2.0;
      gross_lot_high     = 4.0;
      gross_lot_danger   = 6.0;
      gross_lot_critical = 8.0;

      net_lot_moderate = 1.0;
      net_lot_high     = 2.0;
      net_lot_danger   = 3.0;
      net_lot_critical = 4.0;

      imbalance_moderate = 35.0;
      imbalance_high     = 60.0;
      imbalance_danger   = 80.0;
      imbalance_critical = 95.0;

      concentration_moderate = 60.0;
      concentration_high     = 75.0;
      concentration_danger   = 90.0;
      concentration_critical = 98.0;

      position_count_moderate = 6.0;
      position_count_high     = 12.0;
      position_count_danger   = 20.0;
      position_count_critical = 30.0;
     }
  };

struct NOAT_ExposureHealth
  {
   int schema_version;
   bool valid;

   int total_positions;
   int buy_positions;
   int sell_positions;
   double buy_lot;
   double sell_lot;
   double gross_lot;
   double net_lot;
   double imbalance_ratio_pct;
   double concentration_ratio_pct;
   double floating_pnl;
   double buy_floating_pnl;
   double sell_floating_pnl;
   double largest_position_lot;
   string largest_symbol;
   double largest_symbol_lot;

   double gross_lot_score;
   double net_lot_score;
   double imbalance_score;
   double concentration_score;
   double position_count_score;
   double overall_score;

   ENUM_NOAT_EXPOSURE_STAGE gross_lot_stage;
   ENUM_NOAT_EXPOSURE_STAGE net_lot_stage;
   ENUM_NOAT_EXPOSURE_STAGE imbalance_stage;
   ENUM_NOAT_EXPOSURE_STAGE concentration_stage;
   ENUM_NOAT_EXPOSURE_STAGE position_count_stage;
   ENUM_NOAT_EXPOSURE_STAGE final_stage;
   ENUM_NOAT_EXPOSURE_COMPONENT weakest_component;

   NOAT_SymbolExposure symbol_exposures[];
   NOAT_MagicExposure magic_exposures[];
   string reason;

   void Reset()
     {
      schema_version=NOAT_EXPOSURE_INTELLIGENCE_SCHEMA_VERSION;
      valid=false;
      total_positions=0;
      buy_positions=0;
      sell_positions=0;
      buy_lot=0.0;
      sell_lot=0.0;
      gross_lot=0.0;
      net_lot=0.0;
      imbalance_ratio_pct=0.0;
      concentration_ratio_pct=0.0;
      floating_pnl=0.0;
      buy_floating_pnl=0.0;
      sell_floating_pnl=0.0;
      largest_position_lot=0.0;
      largest_symbol="";
      largest_symbol_lot=0.0;
      gross_lot_score=0.0;
      net_lot_score=0.0;
      imbalance_score=0.0;
      concentration_score=0.0;
      position_count_score=0.0;
      overall_score=0.0;
      gross_lot_stage=NOAT_EXPOSURE_STAGE_UNKNOWN;
      net_lot_stage=NOAT_EXPOSURE_STAGE_UNKNOWN;
      imbalance_stage=NOAT_EXPOSURE_STAGE_UNKNOWN;
      concentration_stage=NOAT_EXPOSURE_STAGE_UNKNOWN;
      position_count_stage=NOAT_EXPOSURE_STAGE_UNKNOWN;
      final_stage=NOAT_EXPOSURE_STAGE_UNKNOWN;
      weakest_component=NOAT_EXPOSURE_COMPONENT_NONE;
      ArrayResize(symbol_exposures,0);
      ArrayResize(magic_exposures,0);
      reason="NOT_EVALUATED";
     }
  };

#endif
