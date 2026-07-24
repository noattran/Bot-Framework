#ifndef __NOAT_STRESS_TYPES_MQH__
#define __NOAT_STRESS_TYPES_MQH__

#define NOAT_STRESS_INTELLIGENCE_SCHEMA_VERSION 1

enum ENUM_NOAT_STRESS_STAGE
  {
   NOAT_STRESS_STAGE_LOW      = 0,
   NOAT_STRESS_STAGE_MODERATE = 1,
   NOAT_STRESS_STAGE_HIGH     = 2,
   NOAT_STRESS_STAGE_DANGER   = 3,
   NOAT_STRESS_STAGE_CRITICAL = 4,
   NOAT_STRESS_STAGE_UNKNOWN  = 5
  };

enum ENUM_NOAT_STRESS_COMPONENT
  {
   NOAT_STRESS_COMPONENT_NONE             = 0,
   NOAT_STRESS_COMPONENT_EQUITY_DRAWDOWN  = 1,
   NOAT_STRESS_COMPONENT_MARGIN_LEVEL     = 2,
   NOAT_STRESS_COMPONENT_FREE_MARGIN      = 3,
   NOAT_STRESS_COMPONENT_FLOATING_LOSS    = 4,
   NOAT_STRESS_COMPONENT_EXPOSURE         = 5,
   NOAT_STRESS_COMPONENT_LOSS_VELOCITY    = 6
  };

enum ENUM_NOAT_STRESS_RECOMMENDATION
  {
   NOAT_STRESS_ACTION_ALLOW             = 0,
   NOAT_STRESS_ACTION_WAIT              = 1,
   NOAT_STRESS_ACTION_REDUCE_EXPOSURE   = 2,
   NOAT_STRESS_ACTION_BLOCK_NEW_ORDER   = 3,
   NOAT_STRESS_ACTION_EMERGENCY_EXIT    = 4
  };

string NOAT_StressStageToString(const ENUM_NOAT_STRESS_STAGE stage)
  {
   switch(stage)
     {
      case NOAT_STRESS_STAGE_LOW:      return "LOW";
      case NOAT_STRESS_STAGE_MODERATE: return "MODERATE";
      case NOAT_STRESS_STAGE_HIGH:     return "HIGH";
      case NOAT_STRESS_STAGE_DANGER:   return "DANGER";
      case NOAT_STRESS_STAGE_CRITICAL: return "CRITICAL";
      default:                         return "UNKNOWN";
     }
  }

string NOAT_StressComponentToString(const ENUM_NOAT_STRESS_COMPONENT component)
  {
   switch(component)
     {
      case NOAT_STRESS_COMPONENT_EQUITY_DRAWDOWN: return "EQUITY_DRAWDOWN";
      case NOAT_STRESS_COMPONENT_MARGIN_LEVEL:    return "MARGIN_LEVEL";
      case NOAT_STRESS_COMPONENT_FREE_MARGIN:     return "FREE_MARGIN";
      case NOAT_STRESS_COMPONENT_FLOATING_LOSS:   return "FLOATING_LOSS";
      case NOAT_STRESS_COMPONENT_EXPOSURE:        return "EXPOSURE";
      case NOAT_STRESS_COMPONENT_LOSS_VELOCITY:   return "LOSS_VELOCITY";
      default:                                    return "NONE";
     }
  }

string NOAT_StressRecommendationToString(const ENUM_NOAT_STRESS_RECOMMENDATION action)
  {
   switch(action)
     {
      case NOAT_STRESS_ACTION_ALLOW:           return "ALLOW";
      case NOAT_STRESS_ACTION_WAIT:            return "WAIT";
      case NOAT_STRESS_ACTION_REDUCE_EXPOSURE: return "REDUCE_EXPOSURE";
      case NOAT_STRESS_ACTION_BLOCK_NEW_ORDER: return "BLOCK_NEW_ORDER";
      case NOAT_STRESS_ACTION_EMERGENCY_EXIT:  return "EMERGENCY_EXIT";
      default:                                 return "WAIT";
     }
  }

struct NOAT_StressInput
  {
   double balance;
   double equity;
   double margin_used;
   double free_margin;
   double margin_level_pct;
   double floating_pnl;

   bool   previous_sample_valid;
   double previous_equity;
   long   previous_time_msc;
   long   current_time_msc;

   void Reset()
     {
      balance=0.0;
      equity=0.0;
      margin_used=0.0;
      free_margin=0.0;
      margin_level_pct=0.0;
      floating_pnl=0.0;
      previous_sample_valid=false;
      previous_equity=0.0;
      previous_time_msc=0;
      current_time_msc=0;
     }
  };

struct NOAT_StressPolicy
  {
   double weight_equity_drawdown;
   double weight_margin_level;
   double weight_free_margin;
   double weight_floating_loss;
   double weight_exposure;
   double weight_loss_velocity;

   double drawdown_moderate;
   double drawdown_high;
   double drawdown_danger;
   double drawdown_critical;

   double margin_level_moderate;
   double margin_level_high;
   double margin_level_danger;
   double margin_level_critical;

   double free_margin_ratio_moderate;
   double free_margin_ratio_high;
   double free_margin_ratio_danger;
   double free_margin_ratio_critical;

   double floating_loss_ratio_moderate;
   double floating_loss_ratio_high;
   double floating_loss_ratio_danger;
   double floating_loss_ratio_critical;

   double loss_velocity_moderate;
   double loss_velocity_high;
   double loss_velocity_danger;
   double loss_velocity_critical;

   void SetDefaults()
     {
      weight_equity_drawdown=0.25;
      weight_margin_level=0.20;
      weight_free_margin=0.15;
      weight_floating_loss=0.15;
      weight_exposure=0.15;
      weight_loss_velocity=0.10;

      drawdown_moderate=5.0;
      drawdown_high=10.0;
      drawdown_danger=20.0;
      drawdown_critical=30.0;

      // Higher margin level is safer. Values are descending risk boundaries.
      margin_level_moderate=500.0;
      margin_level_high=300.0;
      margin_level_danger=180.0;
      margin_level_critical=120.0;

      // Free margin as percentage of balance; lower is worse.
      free_margin_ratio_moderate=80.0;
      free_margin_ratio_high=50.0;
      free_margin_ratio_danger=25.0;
      free_margin_ratio_critical=10.0;

      floating_loss_ratio_moderate=3.0;
      floating_loss_ratio_high=7.0;
      floating_loss_ratio_danger=15.0;
      floating_loss_ratio_critical=25.0;

      // Equity deterioration in percent of balance per minute.
      loss_velocity_moderate=0.25;
      loss_velocity_high=0.75;
      loss_velocity_danger=1.50;
      loss_velocity_critical=3.00;
     }
  };

struct NOAT_StressHealth
  {
   int schema_version;
   bool valid;

   double drawdown_pct;
   double free_margin_ratio_pct;
   double floating_loss_ratio_pct;
   double loss_velocity_pct_per_min;

   double equity_drawdown_score;
   double margin_level_score;
   double free_margin_score;
   double floating_loss_score;
   double exposure_score;
   double loss_velocity_score;
   double overall_score;

   ENUM_NOAT_STRESS_STAGE equity_drawdown_stage;
   ENUM_NOAT_STRESS_STAGE margin_level_stage;
   ENUM_NOAT_STRESS_STAGE free_margin_stage;
   ENUM_NOAT_STRESS_STAGE floating_loss_stage;
   ENUM_NOAT_STRESS_STAGE exposure_stage;
   ENUM_NOAT_STRESS_STAGE loss_velocity_stage;
   ENUM_NOAT_STRESS_STAGE final_stage;

   ENUM_NOAT_STRESS_COMPONENT weakest_component;
   ENUM_NOAT_STRESS_RECOMMENDATION recommendation;
   string reason;

   void Reset()
     {
      schema_version=NOAT_STRESS_INTELLIGENCE_SCHEMA_VERSION;
      valid=false;
      drawdown_pct=0.0;
      free_margin_ratio_pct=0.0;
      floating_loss_ratio_pct=0.0;
      loss_velocity_pct_per_min=0.0;
      equity_drawdown_score=0.0;
      margin_level_score=0.0;
      free_margin_score=0.0;
      floating_loss_score=0.0;
      exposure_score=0.0;
      loss_velocity_score=0.0;
      overall_score=0.0;
      equity_drawdown_stage=NOAT_STRESS_STAGE_UNKNOWN;
      margin_level_stage=NOAT_STRESS_STAGE_UNKNOWN;
      free_margin_stage=NOAT_STRESS_STAGE_UNKNOWN;
      floating_loss_stage=NOAT_STRESS_STAGE_UNKNOWN;
      exposure_stage=NOAT_STRESS_STAGE_UNKNOWN;
      loss_velocity_stage=NOAT_STRESS_STAGE_UNKNOWN;
      final_stage=NOAT_STRESS_STAGE_UNKNOWN;
      weakest_component=NOAT_STRESS_COMPONENT_NONE;
      recommendation=NOAT_STRESS_ACTION_WAIT;
      reason="NOT_EVALUATED";
     }
  };

#endif
