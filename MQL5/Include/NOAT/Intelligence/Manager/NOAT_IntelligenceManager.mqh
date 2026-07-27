#ifndef __NOAT_INTELLIGENCE_MANAGER_MQH__
#define __NOAT_INTELLIGENCE_MANAGER_MQH__

#include "NOAT_IntelligenceManagerTypes.mqh"

class CNOAT_IntelligenceManager
  {
private:
   NOAT_UnifiedIntelligence m_state;

   ENUM_NOAT_INTELLIGENCE_DECISION DecisionFromStress(
      const ENUM_NOAT_STRESS_RECOMMENDATION recommendation) const
     {
      switch(recommendation)
        {
         case NOAT_STRESS_ACTION_ALLOW:           return NOAT_INTELLIGENCE_DECISION_ALLOW;
         case NOAT_STRESS_ACTION_WAIT:            return NOAT_INTELLIGENCE_DECISION_WAIT;
         case NOAT_STRESS_ACTION_REDUCE_EXPOSURE: return NOAT_INTELLIGENCE_DECISION_REDUCE;
         case NOAT_STRESS_ACTION_BLOCK_NEW_ORDER: return NOAT_INTELLIGENCE_DECISION_BLOCK;
         case NOAT_STRESS_ACTION_EMERGENCY_EXIT:  return NOAT_INTELLIGENCE_DECISION_EMERGENCY_STOP;
         default:                                 return NOAT_INTELLIGENCE_DECISION_WAIT;
        }
     }

   ENUM_NOAT_INTELLIGENCE_DECISION DecisionFromExposure(
      const ENUM_NOAT_EXPOSURE_STAGE stage,
      const NOAT_IntelligenceManagerPolicy &policy) const
     {
      if(stage==NOAT_EXPOSURE_STAGE_CRITICAL)
        {
         if(policy.emergency_from_exposure_critical)
            return NOAT_INTELLIGENCE_DECISION_EMERGENCY_STOP;
         return NOAT_INTELLIGENCE_DECISION_BLOCK;
        }

      if(stage==NOAT_EXPOSURE_STAGE_DANGER && policy.block_new_entry_from_exposure_danger)
         return NOAT_INTELLIGENCE_DECISION_BLOCK;

      if(stage==NOAT_EXPOSURE_STAGE_HIGH && policy.block_scaling_from_exposure_high)
         return NOAT_INTELLIGENCE_DECISION_REDUCE;

      if(stage==NOAT_EXPOSURE_STAGE_MODERATE)
         return NOAT_INTELLIGENCE_DECISION_WAIT;

      return NOAT_INTELLIGENCE_DECISION_ALLOW;
     }

   void ApplyDecisionFlags(NOAT_UnifiedIntelligence &state) const
     {
      state.allow_new_entry=false;
      state.allow_scaling=false;
      state.reduce_exposure=false;
      state.emergency_stop=false;

      switch(state.decision)
        {
         case NOAT_INTELLIGENCE_DECISION_ALLOW:
            state.allow_new_entry=true;
            state.allow_scaling=true;
            break;

         case NOAT_INTELLIGENCE_DECISION_WAIT:
            break;

         case NOAT_INTELLIGENCE_DECISION_REDUCE:
            state.reduce_exposure=true;
            break;

         case NOAT_INTELLIGENCE_DECISION_BLOCK:
            break;

         case NOAT_INTELLIGENCE_DECISION_EMERGENCY_STOP:
            state.reduce_exposure=true;
            state.emergency_stop=true;
            break;

         default:
            break;
        }
     }

public:
   CNOAT_IntelligenceManager()
     {
      m_state.Reset();
     }

   void Reset()
     {
      m_state.Reset();
     }

   bool Evaluate(const NOAT_ExposureHealth &exposure,
                 const NOAT_StressHealth &stress,
                 const NOAT_IntelligenceManagerPolicy &policy,
                 NOAT_UnifiedIntelligence &result)
     {
      result.Reset();
      result.exposure=exposure;
      result.stress=stress;

      if(!exposure.valid || !stress.valid)
        {
         result.decision=NOAT_INTELLIGENCE_DECISION_BLOCK;
         result.primary_source="INPUT";
         result.reason="INPUT_INVALID";
         ApplyDecisionFlags(result);
         m_state=result;
         return !policy.block_on_invalid_input;
        }

      const ENUM_NOAT_INTELLIGENCE_DECISION stress_decision=
         DecisionFromStress(stress.recommendation);
      const ENUM_NOAT_INTELLIGENCE_DECISION exposure_decision=
         DecisionFromExposure(exposure.final_stage,policy);

      if((int)stress_decision>=(int)exposure_decision)
        {
         result.decision=stress_decision;
         result.primary_source="STRESS";
        }
      else
        {
         result.decision=exposure_decision;
         result.primary_source="EXPOSURE";
        }

      result.valid=true;
      ApplyDecisionFlags(result);

      result.reason="DECISION="+NOAT_IntelligenceDecisionToString(result.decision);
      result.reason+="; SOURCE="+result.primary_source;
      result.reason+="; EXPOSURE="+NOAT_ExposureStageToString(exposure.final_stage);
      result.reason+="; STRESS="+NOAT_StressStageToString(stress.final_stage);
      result.reason+="; STRESS_ACTION="+NOAT_StressRecommendationToString(stress.recommendation);

      m_state=result;
      return true;
     }

   const NOAT_UnifiedIntelligence GetState() const
     {
      return m_state;
     }
  };

#endif
