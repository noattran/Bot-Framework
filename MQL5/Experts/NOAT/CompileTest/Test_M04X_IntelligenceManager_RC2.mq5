#property strict
#property version "1.801"

#include "../../../Include/NOAT/Intelligence/Manager/NOAT_IntelligenceManager.mqh"

CNOAT_IntelligenceManager g_manager;
NOAT_IntelligenceManagerPolicy g_policy;
int g_pass=0;
int g_fail=0;

void PrepareExposure(NOAT_ExposureHealth &exposure,
                     const ENUM_NOAT_EXPOSURE_STAGE stage)
  {
   exposure.Reset();
   exposure.valid=true;
   exposure.final_stage=stage;
   exposure.reason="TEST";
  }

void PrepareStress(NOAT_StressHealth &stress,
                   const ENUM_NOAT_STRESS_STAGE stage,
                   const ENUM_NOAT_STRESS_RECOMMENDATION recommendation)
  {
   stress.Reset();
   stress.valid=true;
   stress.final_stage=stage;
   stress.recommendation=recommendation;
   stress.reason="TEST";
  }

void AssertDecision(const string name,
                    const NOAT_ExposureHealth &exposure,
                    const NOAT_StressHealth &stress,
                    const ENUM_NOAT_INTELLIGENCE_DECISION expected_decision,
                    const bool expected_entry,
                    const bool expected_scaling,
                    const bool expected_reduce,
                    const bool expected_emergency,
                    const string expected_source)
  {
   NOAT_UnifiedIntelligence state;
   const bool evaluated=g_manager.Evaluate(exposure,stress,g_policy,state);

   const bool passed=(evaluated && state.valid &&
                      state.decision==expected_decision &&
                      state.allow_new_entry==expected_entry &&
                      state.allow_scaling==expected_scaling &&
                      state.reduce_exposure==expected_reduce &&
                      state.emergency_stop==expected_emergency &&
                      state.primary_source==expected_source);

   const string actual_decision=NOAT_IntelligenceDecisionToString(state.decision);
   const string expected_text=NOAT_IntelligenceDecisionToString(expected_decision);

   if(passed)
     {
      g_pass++;
      string log="[M04X-RC2][TC][PASS] ";
      log+=name;
      log+=" decision="+actual_decision;
      log+=" source="+state.primary_source;
      Print(log);
     }
   else
     {
      g_fail++;
      string log="[M04X-RC2][TC][FAIL] ";
      log+=name;
      log+=" expected="+expected_text;
      log+=" actual="+actual_decision;
      log+=" source="+state.primary_source;
      log+=" reason="+state.reason;
      Print(log);
     }
  }

int OnInit()
  {
   g_policy.SetDefaults();

   NOAT_ExposureHealth exposure;
   NOAT_StressHealth stress;

   PrepareExposure(exposure,NOAT_EXPOSURE_STAGE_LOW);
   PrepareStress(stress,NOAT_STRESS_STAGE_LOW,NOAT_STRESS_ACTION_ALLOW);
   AssertDecision("Healthy state",exposure,stress,
                  NOAT_INTELLIGENCE_DECISION_ALLOW,true,true,false,false,"STRESS");

   PrepareExposure(exposure,NOAT_EXPOSURE_STAGE_MODERATE);
   PrepareStress(stress,NOAT_STRESS_STAGE_LOW,NOAT_STRESS_ACTION_ALLOW);
   AssertDecision("Moderate exposure",exposure,stress,
                  NOAT_INTELLIGENCE_DECISION_WAIT,false,false,false,false,"EXPOSURE");

   PrepareExposure(exposure,NOAT_EXPOSURE_STAGE_HIGH);
   PrepareStress(stress,NOAT_STRESS_STAGE_LOW,NOAT_STRESS_ACTION_ALLOW);
   AssertDecision("High exposure",exposure,stress,
                  NOAT_INTELLIGENCE_DECISION_REDUCE,false,false,true,false,"EXPOSURE");

   PrepareExposure(exposure,NOAT_EXPOSURE_STAGE_DANGER);
   PrepareStress(stress,NOAT_STRESS_STAGE_MODERATE,NOAT_STRESS_ACTION_WAIT);
   AssertDecision("Danger exposure",exposure,stress,
                  NOAT_INTELLIGENCE_DECISION_BLOCK,false,false,false,false,"EXPOSURE");

   PrepareExposure(exposure,NOAT_EXPOSURE_STAGE_LOW);
   PrepareStress(stress,NOAT_STRESS_STAGE_HIGH,NOAT_STRESS_ACTION_REDUCE_EXPOSURE);
   AssertDecision("Stress reduction",exposure,stress,
                  NOAT_INTELLIGENCE_DECISION_REDUCE,false,false,true,false,"STRESS");

   PrepareExposure(exposure,NOAT_EXPOSURE_STAGE_MODERATE);
   PrepareStress(stress,NOAT_STRESS_STAGE_DANGER,NOAT_STRESS_ACTION_BLOCK_NEW_ORDER);
   AssertDecision("Stress block",exposure,stress,
                  NOAT_INTELLIGENCE_DECISION_BLOCK,false,false,false,false,"STRESS");

   PrepareExposure(exposure,NOAT_EXPOSURE_STAGE_HIGH);
   PrepareStress(stress,NOAT_STRESS_STAGE_CRITICAL,NOAT_STRESS_ACTION_EMERGENCY_EXIT);
   AssertDecision("Emergency stress",exposure,stress,
                  NOAT_INTELLIGENCE_DECISION_EMERGENCY_STOP,false,false,true,true,"STRESS");

   exposure.Reset();
   PrepareStress(stress,NOAT_STRESS_STAGE_LOW,NOAT_STRESS_ACTION_ALLOW);
   NOAT_UnifiedIntelligence invalid_state;
   const bool invalid_result=g_manager.Evaluate(exposure,stress,g_policy,invalid_state);
   if(!invalid_result && !invalid_state.valid &&
      invalid_state.decision==NOAT_INTELLIGENCE_DECISION_BLOCK &&
      invalid_state.reason=="INPUT_INVALID")
     {
      g_pass++;
      Print("[M04X-RC2][TC][PASS] Invalid input rejected");
     }
   else
     {
      g_fail++;
      Print("[M04X-RC2][TC][FAIL] Invalid input rejection");
     }

   const NOAT_UnifiedIntelligence cached_state=g_manager.GetState();
   if(cached_state.reason=="INPUT_INVALID" &&
      cached_state.decision==NOAT_INTELLIGENCE_DECISION_BLOCK)
     {
      g_pass++;
      Print("[M04X-RC2][TC][PASS] Cached state verified");
     }
   else
     {
      g_fail++;
      Print("[M04X-RC2][TC][FAIL] Cached state verification");
     }

   if(g_fail==0)
      PrintFormat("[M04X-RC2][FINAL][PASS] pass=%d fail=%d unified decision, flags, source and invalid-input handling verified",g_pass,g_fail);
   else
      PrintFormat("[M04X-RC2][FINAL][FAIL] pass=%d fail=%d",g_pass,g_fail);

   return(INIT_SUCCEEDED);
  }

void OnDeinit(const int reason) {}
void OnTick() {}
