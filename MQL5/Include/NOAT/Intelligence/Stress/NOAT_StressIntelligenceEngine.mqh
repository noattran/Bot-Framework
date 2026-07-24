#ifndef __NOAT_STRESS_INTELLIGENCE_ENGINE_MQH__
#define __NOAT_STRESS_INTELLIGENCE_ENGINE_MQH__

#include "NOAT_StressTypes.mqh"
#include "../Exposure/NOAT_ExposureTypes.mqh"

class CNOAT_StressIntelligenceEngine
  {
private:
   static double Clamp(const double value,const double min_value,const double max_value)
     {
      if(value<min_value) return min_value;
      if(value>max_value) return max_value;
      return value;
     }

   static double SafePercent(const double numerator,const double denominator)
     {
      if(MathAbs(denominator)<=DBL_EPSILON) return 0.0;
      return 100.0*numerator/denominator;
     }

   static bool AscendingThresholdsValid(const double moderate,const double high,
                                        const double danger,const double critical)
     {
      return (moderate>=0.0 && moderate<high && high<danger && danger<critical);
     }

   static bool DescendingThresholdsValid(const double moderate,const double high,
                                         const double danger,const double critical)
     {
      return (moderate>high && high>danger && danger>critical && critical>=0.0);
     }

   static bool ValidatePolicy(const NOAT_StressPolicy &policy,string &reason)
     {
      const double weight_sum=policy.weight_equity_drawdown+policy.weight_margin_level+
                              policy.weight_free_margin+policy.weight_floating_loss+
                              policy.weight_exposure+policy.weight_loss_velocity;
      if(weight_sum<=DBL_EPSILON)
        {
         reason="POLICY_WEIGHT_SUM_INVALID";
         return false;
        }

      if(!AscendingThresholdsValid(policy.drawdown_moderate,policy.drawdown_high,
                                   policy.drawdown_danger,policy.drawdown_critical) ||
         !DescendingThresholdsValid(policy.margin_level_moderate,policy.margin_level_high,
                                    policy.margin_level_danger,policy.margin_level_critical) ||
         !DescendingThresholdsValid(policy.free_margin_ratio_moderate,policy.free_margin_ratio_high,
                                    policy.free_margin_ratio_danger,policy.free_margin_ratio_critical) ||
         !AscendingThresholdsValid(policy.floating_loss_ratio_moderate,policy.floating_loss_ratio_high,
                                   policy.floating_loss_ratio_danger,policy.floating_loss_ratio_critical) ||
         !AscendingThresholdsValid(policy.loss_velocity_moderate,policy.loss_velocity_high,
                                   policy.loss_velocity_danger,policy.loss_velocity_critical))
        {
         reason="POLICY_THRESHOLDS_INVALID";
         return false;
        }

      reason="OK";
      return true;
     }

   static ENUM_NOAT_STRESS_STAGE HigherIsWorseStage(const double value,
                                                     const double moderate,
                                                     const double high,
                                                     const double danger,
                                                     const double critical)
     {
      if(value<moderate) return NOAT_STRESS_STAGE_LOW;
      if(value<high)     return NOAT_STRESS_STAGE_MODERATE;
      if(value<danger)   return NOAT_STRESS_STAGE_HIGH;
      if(value<critical) return NOAT_STRESS_STAGE_DANGER;
      return NOAT_STRESS_STAGE_CRITICAL;
     }

   static ENUM_NOAT_STRESS_STAGE LowerIsWorseStage(const double value,
                                                    const double moderate,
                                                    const double high,
                                                    const double danger,
                                                    const double critical)
     {
      if(value>moderate) return NOAT_STRESS_STAGE_LOW;
      if(value>high)     return NOAT_STRESS_STAGE_MODERATE;
      if(value>danger)   return NOAT_STRESS_STAGE_HIGH;
      if(value>critical) return NOAT_STRESS_STAGE_DANGER;
      return NOAT_STRESS_STAGE_CRITICAL;
     }

   static double StageScore(const ENUM_NOAT_STRESS_STAGE stage)
     {
      switch(stage)
        {
         case NOAT_STRESS_STAGE_LOW:      return 100.0;
         case NOAT_STRESS_STAGE_MODERATE: return 80.0;
         case NOAT_STRESS_STAGE_HIGH:     return 60.0;
         case NOAT_STRESS_STAGE_DANGER:   return 35.0;
         case NOAT_STRESS_STAGE_CRITICAL: return 10.0;
         default:                         return 0.0;
        }
     }

   static ENUM_NOAT_STRESS_STAGE ExposureStageToStress(const ENUM_NOAT_EXPOSURE_STAGE stage)
     {
      switch(stage)
        {
         case NOAT_EXPOSURE_STAGE_LOW:      return NOAT_STRESS_STAGE_LOW;
         case NOAT_EXPOSURE_STAGE_MODERATE: return NOAT_STRESS_STAGE_MODERATE;
         case NOAT_EXPOSURE_STAGE_HIGH:     return NOAT_STRESS_STAGE_HIGH;
         case NOAT_EXPOSURE_STAGE_DANGER:   return NOAT_STRESS_STAGE_DANGER;
         case NOAT_EXPOSURE_STAGE_CRITICAL: return NOAT_STRESS_STAGE_CRITICAL;
         default:                           return NOAT_STRESS_STAGE_UNKNOWN;
        }
     }

   static int ComponentPriority(const ENUM_NOAT_STRESS_COMPONENT component)
     {
      switch(component)
        {
         case NOAT_STRESS_COMPONENT_MARGIN_LEVEL:    return 1;
         case NOAT_STRESS_COMPONENT_EQUITY_DRAWDOWN: return 2;
         case NOAT_STRESS_COMPONENT_FLOATING_LOSS:   return 3;
         case NOAT_STRESS_COMPONENT_LOSS_VELOCITY:   return 4;
         case NOAT_STRESS_COMPONENT_FREE_MARGIN:     return 5;
         case NOAT_STRESS_COMPONENT_EXPOSURE:        return 6;
         default:                                    return 100;
        }
     }

   static void ConsiderWeakest(const ENUM_NOAT_STRESS_STAGE stage,
                               const double score,
                               const ENUM_NOAT_STRESS_COMPONENT component,
                               ENUM_NOAT_STRESS_STAGE &weakest_stage,
                               double &weakest_score,
                               ENUM_NOAT_STRESS_COMPONENT &weakest_component)
     {
      if(stage>weakest_stage)
        {
         weakest_stage=stage;
         weakest_score=score;
         weakest_component=component;
         return;
        }

      if(stage<weakest_stage || stage==NOAT_STRESS_STAGE_LOW)
         return;

      const int new_priority=ComponentPriority(component);
      const int current_priority=ComponentPriority(weakest_component);
      if(new_priority<current_priority ||
         (new_priority==current_priority && score<weakest_score))
        {
         weakest_score=score;
         weakest_component=component;
        }
     }

   static ENUM_NOAT_STRESS_RECOMMENDATION RecommendationForStage(const ENUM_NOAT_STRESS_STAGE stage)
     {
      switch(stage)
        {
         case NOAT_STRESS_STAGE_LOW:      return NOAT_STRESS_ACTION_ALLOW;
         case NOAT_STRESS_STAGE_MODERATE: return NOAT_STRESS_ACTION_WAIT;
         case NOAT_STRESS_STAGE_HIGH:     return NOAT_STRESS_ACTION_REDUCE_EXPOSURE;
         case NOAT_STRESS_STAGE_DANGER:   return NOAT_STRESS_ACTION_BLOCK_NEW_ORDER;
         case NOAT_STRESS_STAGE_CRITICAL: return NOAT_STRESS_ACTION_EMERGENCY_EXIT;
         default:                         return NOAT_STRESS_ACTION_WAIT;
        }
     }

public:
   bool Evaluate(const NOAT_StressInput &stress_input,
                 const NOAT_ExposureHealth &exposure,
                 const NOAT_StressPolicy &policy,
                 NOAT_StressHealth &health)
     {
      health.Reset();

      string policy_reason="";
      if(!ValidatePolicy(policy,policy_reason))
        {
         health.reason=policy_reason;
         return false;
        }

      if(stress_input.balance<=DBL_EPSILON || stress_input.equity<0.0 || stress_input.margin_used<0.0 ||
         stress_input.free_margin<0.0 || stress_input.margin_level_pct<0.0)
        {
         health.reason="INPUT_ACCOUNT_INVALID";
         return false;
        }

      if(!exposure.valid)
        {
         health.reason="INPUT_EXPOSURE_INVALID";
         return false;
        }

      health.drawdown_pct=SafePercent(MathMax(0.0,stress_input.balance-stress_input.equity),stress_input.balance);
      health.free_margin_ratio_pct=SafePercent(stress_input.free_margin,stress_input.balance);
      health.floating_loss_ratio_pct=SafePercent(MathMax(0.0,-stress_input.floating_pnl),stress_input.balance);

      health.loss_velocity_pct_per_min=0.0;
      if(stress_input.previous_sample_valid && stress_input.current_time_msc>stress_input.previous_time_msc)
        {
         const double elapsed_minutes=(double)(stress_input.current_time_msc-stress_input.previous_time_msc)/60000.0;
         const double equity_loss=MathMax(0.0,stress_input.previous_equity-stress_input.equity);
         health.loss_velocity_pct_per_min=SafePercent(equity_loss,stress_input.balance)/MathMax(elapsed_minutes,DBL_EPSILON);
        }

      health.equity_drawdown_stage=HigherIsWorseStage(health.drawdown_pct,
                                                      policy.drawdown_moderate,policy.drawdown_high,
                                                      policy.drawdown_danger,policy.drawdown_critical);

      // A flat account has no margin stress even if MT5 reports margin level as zero.
      if(stress_input.margin_used<=DBL_EPSILON)
         health.margin_level_stage=NOAT_STRESS_STAGE_LOW;
      else
         health.margin_level_stage=LowerIsWorseStage(stress_input.margin_level_pct,
                                                     policy.margin_level_moderate,policy.margin_level_high,
                                                     policy.margin_level_danger,policy.margin_level_critical);

      health.free_margin_stage=LowerIsWorseStage(health.free_margin_ratio_pct,
                                                policy.free_margin_ratio_moderate,policy.free_margin_ratio_high,
                                                policy.free_margin_ratio_danger,policy.free_margin_ratio_critical);
      health.floating_loss_stage=HigherIsWorseStage(health.floating_loss_ratio_pct,
                                                   policy.floating_loss_ratio_moderate,policy.floating_loss_ratio_high,
                                                   policy.floating_loss_ratio_danger,policy.floating_loss_ratio_critical);
      health.exposure_stage=ExposureStageToStress(exposure.final_stage);
      health.loss_velocity_stage=HigherIsWorseStage(health.loss_velocity_pct_per_min,
                                                   policy.loss_velocity_moderate,policy.loss_velocity_high,
                                                   policy.loss_velocity_danger,policy.loss_velocity_critical);

      health.equity_drawdown_score=StageScore(health.equity_drawdown_stage);
      health.margin_level_score=StageScore(health.margin_level_stage);
      health.free_margin_score=StageScore(health.free_margin_stage);
      health.floating_loss_score=StageScore(health.floating_loss_stage);
      health.exposure_score=StageScore(health.exposure_stage);
      health.loss_velocity_score=StageScore(health.loss_velocity_stage);

      const double weight_sum=policy.weight_equity_drawdown+policy.weight_margin_level+
                              policy.weight_free_margin+policy.weight_floating_loss+
                              policy.weight_exposure+policy.weight_loss_velocity;
      health.overall_score=(health.equity_drawdown_score*policy.weight_equity_drawdown+
                            health.margin_level_score*policy.weight_margin_level+
                            health.free_margin_score*policy.weight_free_margin+
                            health.floating_loss_score*policy.weight_floating_loss+
                            health.exposure_score*policy.weight_exposure+
                            health.loss_velocity_score*policy.weight_loss_velocity)/weight_sum;
      health.overall_score=Clamp(health.overall_score,0.0,100.0);

      ENUM_NOAT_STRESS_STAGE weakest_stage=NOAT_STRESS_STAGE_LOW;
      double weakest_score=DBL_MAX;
      health.weakest_component=NOAT_STRESS_COMPONENT_NONE;
      ConsiderWeakest(health.equity_drawdown_stage,health.equity_drawdown_score,
                      NOAT_STRESS_COMPONENT_EQUITY_DRAWDOWN,
                      weakest_stage,weakest_score,health.weakest_component);
      ConsiderWeakest(health.margin_level_stage,health.margin_level_score,
                      NOAT_STRESS_COMPONENT_MARGIN_LEVEL,
                      weakest_stage,weakest_score,health.weakest_component);
      ConsiderWeakest(health.free_margin_stage,health.free_margin_score,
                      NOAT_STRESS_COMPONENT_FREE_MARGIN,
                      weakest_stage,weakest_score,health.weakest_component);
      ConsiderWeakest(health.floating_loss_stage,health.floating_loss_score,
                      NOAT_STRESS_COMPONENT_FLOATING_LOSS,
                      weakest_stage,weakest_score,health.weakest_component);
      ConsiderWeakest(health.exposure_stage,health.exposure_score,
                      NOAT_STRESS_COMPONENT_EXPOSURE,
                      weakest_stage,weakest_score,health.weakest_component);
      ConsiderWeakest(health.loss_velocity_stage,health.loss_velocity_score,
                      NOAT_STRESS_COMPONENT_LOSS_VELOCITY,
                      weakest_stage,weakest_score,health.weakest_component);

      health.final_stage=weakest_stage;
      health.recommendation=RecommendationForStage(health.final_stage);
      health.valid=true;
      health.reason="PASS";
      return true;
     }
  };

#endif
