#property strict
#property version "1.701"

#include "../../../Include/NOAT/Intelligence/Stress/NOAT_StressIntelligenceEngine.mqh"

CNOAT_StressIntelligenceEngine g_engine;
NOAT_StressPolicy g_policy;
int g_pass=0;
int g_fail=0;

void PrepareExposure(NOAT_ExposureHealth &exposure,const ENUM_NOAT_EXPOSURE_STAGE stage)
  {
   exposure.Reset();
   exposure.valid=true;
   exposure.final_stage=stage;
   exposure.overall_score=100.0-20.0*(double)stage;
   exposure.reason="PASS";
  }

void PrepareInput(NOAT_StressInput &stress_input,const double balance,const double equity,
                  const double margin_used,const double free_margin,
                  const double margin_level,const double floating_pnl)
  {
   stress_input.Reset();
   stress_input.balance=balance;
   stress_input.equity=equity;
   stress_input.margin_used=margin_used;
   stress_input.free_margin=free_margin;
   stress_input.margin_level_pct=margin_level;
   stress_input.floating_pnl=floating_pnl;
  }

void AssertCase(const string name,const NOAT_StressInput &stress_input,
                const NOAT_ExposureHealth &exposure,
                const ENUM_NOAT_STRESS_STAGE expected_stage,
                const ENUM_NOAT_STRESS_COMPONENT expected_weakest,
                const ENUM_NOAT_STRESS_RECOMMENDATION expected_action)
  {
   NOAT_StressHealth health;
   const bool evaluated=g_engine.Evaluate(stress_input,exposure,g_policy,health);
   const bool passed=(evaluated && health.valid &&
                      health.final_stage==expected_stage &&
                      health.weakest_component==expected_weakest &&
                      health.recommendation==expected_action);

   if(passed)
     {
      g_pass++;
      PrintFormat("[M04D-RC1][TC][PASS] %s score=%.2f stage=%s weakest=%s action=%s",
                  name,health.overall_score,
                  NOAT_StressStageToString(health.final_stage),
                  NOAT_StressComponentToString(health.weakest_component),
                  NOAT_StressRecommendationToString(health.recommendation));
     }
   else
     {
      g_fail++;
      PrintFormat("[M04D-RC1][TC][FAIL] %s expected=%s/%s/%s actual=%s/%s/%s reason=%s",
                  name,
                  NOAT_StressStageToString(expected_stage),
                  NOAT_StressComponentToString(expected_weakest),
                  NOAT_StressRecommendationToString(expected_action),
                  NOAT_StressStageToString(health.final_stage),
                  NOAT_StressComponentToString(health.weakest_component),
                  NOAT_StressRecommendationToString(health.recommendation),
                  health.reason);
      PrintFormat("[M04D-RC1][DATA] dd=%.2f margin=%.2f free=%.2f float_loss=%.2f velocity=%.2f exposure=%s",
                  health.drawdown_pct,stress_input.margin_level_pct,health.free_margin_ratio_pct,
                  health.floating_loss_ratio_pct,health.loss_velocity_pct_per_min,
                  NOAT_StressStageToString(health.exposure_stage));
     }
  }

int OnInit()
  {
   g_policy.SetDefaults();

   NOAT_StressInput stress_input;
   NOAT_ExposureHealth exposure;

   // TC01: Flat healthy account.
   PrepareInput(stress_input,10000.0,10000.0,0.0,10000.0,0.0,0.0);
   PrepareExposure(exposure,NOAT_EXPOSURE_STAGE_LOW);
   AssertCase("Healthy flat account",stress_input,exposure,
              NOAT_STRESS_STAGE_LOW,NOAT_STRESS_COMPONENT_NONE,NOAT_STRESS_ACTION_ALLOW);

   // TC02: Moderate drawdown is the only stressed component.
   PrepareInput(stress_input,10000.0,9400.0,1000.0,8400.0,940.0,-600.0);
   PrepareExposure(exposure,NOAT_EXPOSURE_STAGE_LOW);
   AssertCase("Moderate drawdown",stress_input,exposure,
              NOAT_STRESS_STAGE_MODERATE,NOAT_STRESS_COMPONENT_EQUITY_DRAWDOWN,NOAT_STRESS_ACTION_WAIT);

   // TC03: High exposure propagated from M04C.
   PrepareInput(stress_input,10000.0,9800.0,1000.0,8800.0,980.0,-200.0);
   PrepareExposure(exposure,NOAT_EXPOSURE_STAGE_HIGH);
   AssertCase("High exposure",stress_input,exposure,
              NOAT_STRESS_STAGE_HIGH,NOAT_STRESS_COMPONENT_EXPOSURE,NOAT_STRESS_ACTION_REDUCE_EXPOSURE);

   // TC04: Danger margin level.
   PrepareInput(stress_input,10000.0,9200.0,6000.0,3200.0,150.0,-800.0);
   PrepareExposure(exposure,NOAT_EXPOSURE_STAGE_MODERATE);
   AssertCase("Danger margin level",stress_input,exposure,
              NOAT_STRESS_STAGE_DANGER,NOAT_STRESS_COMPONENT_MARGIN_LEVEL,NOAT_STRESS_ACTION_BLOCK_NEW_ORDER);

   // TC05: Critical drawdown/floating loss; drawdown wins business priority.
   PrepareInput(stress_input,10000.0,6800.0,2000.0,4800.0,340.0,-3200.0);
   PrepareExposure(exposure,NOAT_EXPOSURE_STAGE_HIGH);
   AssertCase("Critical equity loss",stress_input,exposure,
              NOAT_STRESS_STAGE_CRITICAL,NOAT_STRESS_COMPONENT_EQUITY_DRAWDOWN,NOAT_STRESS_ACTION_EMERGENCY_EXIT);

   // TC06: Rapid equity deterioration causes danger velocity.
   PrepareInput(stress_input,10000.0,9700.0,1000.0,8700.0,970.0,-300.0);
   stress_input.previous_sample_valid=true;
   stress_input.previous_equity=9900.0;
   stress_input.previous_time_msc=1000000;
   stress_input.current_time_msc=1060000;
   PrepareExposure(exposure,NOAT_EXPOSURE_STAGE_LOW);
   AssertCase("Danger loss velocity",stress_input,exposure,
              NOAT_STRESS_STAGE_DANGER,NOAT_STRESS_COMPONENT_LOSS_VELOCITY,NOAT_STRESS_ACTION_BLOCK_NEW_ORDER);

   // TC07: Critical margin overrides other critical components by priority.
   PrepareInput(stress_input,10000.0,7000.0,6500.0,500.0,100.0,-3000.0);
   PrepareExposure(exposure,NOAT_EXPOSURE_STAGE_CRITICAL);
   AssertCase("Critical combined stress",stress_input,exposure,
              NOAT_STRESS_STAGE_CRITICAL,NOAT_STRESS_COMPONENT_MARGIN_LEVEL,NOAT_STRESS_ACTION_EMERGENCY_EXIT);

   // TC08: Invalid exposure must reject evaluation.
   PrepareInput(stress_input,10000.0,10000.0,0.0,10000.0,0.0,0.0);
   exposure.Reset();
   NOAT_StressHealth invalid_health;
   const bool invalid_result=g_engine.Evaluate(stress_input,exposure,g_policy,invalid_health);
   if(!invalid_result && !invalid_health.valid && invalid_health.reason=="INPUT_EXPOSURE_INVALID")
     {
      g_pass++;
      Print("[M04D-RC1][TC][PASS] Invalid exposure rejected");
     }
   else
     {
      g_fail++;
      PrintFormat("[M04D-RC1][TC][FAIL] Invalid exposure rejected reason=%s",invalid_health.reason);
     }

   if(g_fail==0)
      PrintFormat("[M04D-RC1][FINAL][PASS] pass=%d fail=%d stress aggregation, stage, weakest component and recommendation verified",g_pass,g_fail);
   else
      PrintFormat("[M04D-RC1][FINAL][FAIL] pass=%d fail=%d",g_pass,g_fail);

   return(INIT_SUCCEEDED);
  }

void OnDeinit(const int reason) {}
void OnTick() {}
