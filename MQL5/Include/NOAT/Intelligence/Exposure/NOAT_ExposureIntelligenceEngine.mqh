#ifndef __NOAT_EXPOSURE_INTELLIGENCE_ENGINE_MQH__
#define __NOAT_EXPOSURE_INTELLIGENCE_ENGINE_MQH__

#include "NOAT_ExposureTypes.mqh"

class CNOAT_ExposureIntelligenceEngine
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
      if(denominator<=DBL_EPSILON) return 0.0;
      return 100.0*numerator/denominator;
     }

   static bool ThresholdsValid(const double moderate,const double high,
                               const double danger,const double critical)
     {
      return (moderate>=0.0 && moderate<high && high<danger && danger<critical);
     }

   static bool ValidatePolicy(const NOAT_ExposurePolicy &policy,string &reason)
     {
      const double weight_sum=policy.weight_gross_lot+policy.weight_net_lot+
                              policy.weight_imbalance+policy.weight_concentration+
                              policy.weight_position_count;
      if(weight_sum<=DBL_EPSILON)
        {
         reason="POLICY_WEIGHT_SUM_INVALID";
         return false;
        }
      if(!ThresholdsValid(policy.gross_lot_moderate,policy.gross_lot_high,
                          policy.gross_lot_danger,policy.gross_lot_critical) ||
         !ThresholdsValid(policy.net_lot_moderate,policy.net_lot_high,
                          policy.net_lot_danger,policy.net_lot_critical) ||
         !ThresholdsValid(policy.imbalance_moderate,policy.imbalance_high,
                          policy.imbalance_danger,policy.imbalance_critical) ||
         !ThresholdsValid(policy.concentration_moderate,policy.concentration_high,
                          policy.concentration_danger,policy.concentration_critical) ||
         !ThresholdsValid(policy.position_count_moderate,policy.position_count_high,
                          policy.position_count_danger,policy.position_count_critical))
        {
         reason="POLICY_THRESHOLDS_INVALID";
         return false;
        }
      reason="OK";
      return true;
     }

   static ENUM_NOAT_EXPOSURE_STAGE LowerIsBetterStage(const double value,
                                                       const double moderate,
                                                       const double high,
                                                       const double danger,
                                                       const double critical)
     {
      if(value<moderate) return NOAT_EXPOSURE_STAGE_LOW;
      if(value<high)     return NOAT_EXPOSURE_STAGE_MODERATE;
      if(value<danger)   return NOAT_EXPOSURE_STAGE_HIGH;
      if(value<critical) return NOAT_EXPOSURE_STAGE_DANGER;
      return NOAT_EXPOSURE_STAGE_CRITICAL;
     }

   static double LowerIsBetterScore(const double value,
                                    const double moderate,
                                    const double high,
                                    const double danger,
                                    const double critical)
     {
      if(value<moderate)
         return Clamp(100.0-10.0*value/MathMax(moderate,DBL_EPSILON),90.0,100.0);
      if(value<high)
         return 70.0+20.0*(high-value)/MathMax(high-moderate,DBL_EPSILON);
      if(value<danger)
         return 45.0+25.0*(danger-value)/MathMax(danger-high,DBL_EPSILON);
      if(value<critical)
         return 20.0+25.0*(critical-value)/MathMax(critical-danger,DBL_EPSILON);
      return Clamp(20.0*(1.0-(value-critical)/MathMax(critical,DBL_EPSILON)),0.0,20.0);
     }

   static int FindSymbolIndex(const NOAT_ExposureHealth &health,const string symbol)
     {
      const int count=ArraySize(health.symbol_exposures);
      for(int i=0;i<count;i++)
         if(health.symbol_exposures[i].symbol==symbol)
            return i;
      return -1;
     }

   static int FindMagicIndex(const NOAT_ExposureHealth &health,const long magic)
     {
      const int count=ArraySize(health.magic_exposures);
      for(int i=0;i<count;i++)
         if(health.magic_exposures[i].magic==magic)
            return i;
      return -1;
     }

   static void AddSymbolExposure(const NOAT_ExposurePosition &position,NOAT_ExposureHealth &health)
     {
      int index=FindSymbolIndex(health,position.symbol);
      if(index<0)
        {
         index=ArraySize(health.symbol_exposures);
         ArrayResize(health.symbol_exposures,index+1);
         health.symbol_exposures[index].symbol=position.symbol;
         health.symbol_exposures[index].total_positions=0;
         health.symbol_exposures[index].buy_positions=0;
         health.symbol_exposures[index].sell_positions=0;
         health.symbol_exposures[index].buy_lot=0.0;
         health.symbol_exposures[index].sell_lot=0.0;
         health.symbol_exposures[index].gross_lot=0.0;
         health.symbol_exposures[index].net_lot=0.0;
         health.symbol_exposures[index].floating_pnl=0.0;
        }

      health.symbol_exposures[index].total_positions++;
      health.symbol_exposures[index].gross_lot+=position.volume;
      health.symbol_exposures[index].floating_pnl+=position.profit;
      if(position.type==POSITION_TYPE_BUY)
        {
         health.symbol_exposures[index].buy_positions++;
         health.symbol_exposures[index].buy_lot+=position.volume;
        }
      else
        {
         health.symbol_exposures[index].sell_positions++;
         health.symbol_exposures[index].sell_lot+=position.volume;
        }
      health.symbol_exposures[index].net_lot=MathAbs(health.symbol_exposures[index].buy_lot-
                                                      health.symbol_exposures[index].sell_lot);
     }

   static void AddMagicExposure(const NOAT_ExposurePosition &position,NOAT_ExposureHealth &health)
     {
      int index=FindMagicIndex(health,position.magic);
      if(index<0)
        {
         index=ArraySize(health.magic_exposures);
         ArrayResize(health.magic_exposures,index+1);
         health.magic_exposures[index].magic=position.magic;
         health.magic_exposures[index].total_positions=0;
         health.magic_exposures[index].buy_lot=0.0;
         health.magic_exposures[index].sell_lot=0.0;
         health.magic_exposures[index].gross_lot=0.0;
         health.magic_exposures[index].net_lot=0.0;
         health.magic_exposures[index].floating_pnl=0.0;
        }

      health.magic_exposures[index].total_positions++;
      health.magic_exposures[index].gross_lot+=position.volume;
      health.magic_exposures[index].floating_pnl+=position.profit;
      if(position.type==POSITION_TYPE_BUY)
         health.magic_exposures[index].buy_lot+=position.volume;
      else
         health.magic_exposures[index].sell_lot+=position.volume;
      health.magic_exposures[index].net_lot=MathAbs(health.magic_exposures[index].buy_lot-
                                                     health.magic_exposures[index].sell_lot);
     }

   static int ComponentPriority(const ENUM_NOAT_EXPOSURE_COMPONENT component)
     {
      switch(component)
        {
         case NOAT_EXPOSURE_COMPONENT_IMBALANCE:      return 500;
         case NOAT_EXPOSURE_COMPONENT_CONCENTRATION:  return 400;
         case NOAT_EXPOSURE_COMPONENT_NET_LOT:        return 300;
         case NOAT_EXPOSURE_COMPONENT_GROSS_LOT:      return 200;
         case NOAT_EXPOSURE_COMPONENT_POSITION_COUNT: return 100;
         default:                                      return 0;
        }
     }

   static void ConsiderWeakest(const ENUM_NOAT_EXPOSURE_STAGE stage,const double score,
                               const ENUM_NOAT_EXPOSURE_COMPONENT component,
                               ENUM_NOAT_EXPOSURE_STAGE &weakest_stage,double &weakest_score,
                               ENUM_NOAT_EXPOSURE_COMPONENT &weakest_component)
     {
      if(stage==NOAT_EXPOSURE_STAGE_LOW) return;

      const bool worse_stage=((int)stage>(int)weakest_stage);
      const bool same_stage=((int)stage==(int)weakest_stage);
      const bool higher_priority=(ComponentPriority(component)>ComponentPriority(weakest_component));
      const bool same_priority=(ComponentPriority(component)==ComponentPriority(weakest_component));
      const bool lower_score=(score<weakest_score-0.000001);

      if(worse_stage || (same_stage && (higher_priority || (same_priority && lower_score))))
        {
         weakest_stage=stage;
         weakest_score=score;
         weakest_component=component;
        }
     }

public:
   bool Evaluate(const NOAT_ExposureSnapshot &snapshot,
                 const NOAT_ExposurePolicy &policy,
                 NOAT_ExposureHealth &health) const
     {
      health.Reset();

      string validation_reason="";
      if(!ValidatePolicy(policy,validation_reason))
        {
         health.reason=validation_reason;
         return false;
        }

      const int count=ArraySize(snapshot.positions);
      for(int i=0;i<count;i++)
        {
         const NOAT_ExposurePosition position=snapshot.positions[i];
         if(position.symbol=="" || position.volume<=0.0 ||
            (position.type!=POSITION_TYPE_BUY && position.type!=POSITION_TYPE_SELL))
           {
            health.reason="SNAPSHOT_POSITION_INVALID";
            return false;
           }

         health.total_positions++;
         health.gross_lot+=position.volume;
         health.floating_pnl+=position.profit;
         if(position.volume>health.largest_position_lot)
            health.largest_position_lot=position.volume;

         if(position.type==POSITION_TYPE_BUY)
           {
            health.buy_positions++;
            health.buy_lot+=position.volume;
            health.buy_floating_pnl+=position.profit;
           }
         else
           {
            health.sell_positions++;
            health.sell_lot+=position.volume;
            health.sell_floating_pnl+=position.profit;
           }

         AddSymbolExposure(position,health);
         AddMagicExposure(position,health);
        }

      health.net_lot=MathAbs(health.buy_lot-health.sell_lot);
      health.imbalance_ratio_pct=SafePercent(health.net_lot,health.gross_lot);

      const int symbol_count=ArraySize(health.symbol_exposures);
      for(int i=0;i<symbol_count;i++)
        {
         if(health.symbol_exposures[i].gross_lot>health.largest_symbol_lot)
           {
            health.largest_symbol_lot=health.symbol_exposures[i].gross_lot;
            health.largest_symbol=health.symbol_exposures[i].symbol;
           }
        }
      health.concentration_ratio_pct=SafePercent(health.largest_symbol_lot,health.gross_lot);

      health.gross_lot_stage=LowerIsBetterStage(health.gross_lot,
                                                policy.gross_lot_moderate,policy.gross_lot_high,
                                                policy.gross_lot_danger,policy.gross_lot_critical);
      health.net_lot_stage=LowerIsBetterStage(health.net_lot,
                                              policy.net_lot_moderate,policy.net_lot_high,
                                              policy.net_lot_danger,policy.net_lot_critical);
      health.imbalance_stage=LowerIsBetterStage(health.imbalance_ratio_pct,
                                                policy.imbalance_moderate,policy.imbalance_high,
                                                policy.imbalance_danger,policy.imbalance_critical);
      health.concentration_stage=LowerIsBetterStage(health.concentration_ratio_pct,
                                                    policy.concentration_moderate,policy.concentration_high,
                                                    policy.concentration_danger,policy.concentration_critical);
      health.position_count_stage=LowerIsBetterStage((double)health.total_positions,
                                                     policy.position_count_moderate,policy.position_count_high,
                                                     policy.position_count_danger,policy.position_count_critical);

      health.gross_lot_score=LowerIsBetterScore(health.gross_lot,
                                                policy.gross_lot_moderate,policy.gross_lot_high,
                                                policy.gross_lot_danger,policy.gross_lot_critical);
      health.net_lot_score=LowerIsBetterScore(health.net_lot,
                                              policy.net_lot_moderate,policy.net_lot_high,
                                              policy.net_lot_danger,policy.net_lot_critical);
      health.imbalance_score=LowerIsBetterScore(health.imbalance_ratio_pct,
                                                policy.imbalance_moderate,policy.imbalance_high,
                                                policy.imbalance_danger,policy.imbalance_critical);
      health.concentration_score=LowerIsBetterScore(health.concentration_ratio_pct,
                                                    policy.concentration_moderate,policy.concentration_high,
                                                    policy.concentration_danger,policy.concentration_critical);
      health.position_count_score=LowerIsBetterScore((double)health.total_positions,
                                                     policy.position_count_moderate,policy.position_count_high,
                                                     policy.position_count_danger,policy.position_count_critical);

      const double weight_sum=policy.weight_gross_lot+policy.weight_net_lot+
                              policy.weight_imbalance+policy.weight_concentration+
                              policy.weight_position_count;
      health.overall_score=(health.gross_lot_score*policy.weight_gross_lot+
                            health.net_lot_score*policy.weight_net_lot+
                            health.imbalance_score*policy.weight_imbalance+
                            health.concentration_score*policy.weight_concentration+
                            health.position_count_score*policy.weight_position_count)/weight_sum;

      ENUM_NOAT_EXPOSURE_STAGE weakest_stage=NOAT_EXPOSURE_STAGE_LOW;
      double weakest_score=DBL_MAX;
      health.weakest_component=NOAT_EXPOSURE_COMPONENT_NONE;
      ConsiderWeakest(health.gross_lot_stage,health.gross_lot_score,NOAT_EXPOSURE_COMPONENT_GROSS_LOT,
                      weakest_stage,weakest_score,health.weakest_component);
      ConsiderWeakest(health.net_lot_stage,health.net_lot_score,NOAT_EXPOSURE_COMPONENT_NET_LOT,
                      weakest_stage,weakest_score,health.weakest_component);
      ConsiderWeakest(health.imbalance_stage,health.imbalance_score,NOAT_EXPOSURE_COMPONENT_IMBALANCE,
                      weakest_stage,weakest_score,health.weakest_component);
      ConsiderWeakest(health.concentration_stage,health.concentration_score,NOAT_EXPOSURE_COMPONENT_CONCENTRATION,
                      weakest_stage,weakest_score,health.weakest_component);
      ConsiderWeakest(health.position_count_stage,health.position_count_score,NOAT_EXPOSURE_COMPONENT_POSITION_COUNT,
                      weakest_stage,weakest_score,health.weakest_component);

      health.final_stage=weakest_stage;
      health.valid=true;
      health.reason="PASS";
      return true;
     }
  };

#endif
