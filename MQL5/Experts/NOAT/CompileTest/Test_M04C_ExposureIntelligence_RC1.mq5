#property strict
#property version "1.601"

#include <NOAT/Intelligence/Exposure/NOAT_ExposureIntelligenceEngine.mqh>

CNOAT_ExposureIntelligenceEngine g_engine;
NOAT_ExposurePolicy g_policy;
int g_pass=0;
int g_fail=0;

void AddPosition(NOAT_ExposureSnapshot &snapshot,const string symbol,const long magic,
                 const ENUM_POSITION_TYPE type,const double volume,const double profit=0.0)
  {
   const int index=ArraySize(snapshot.positions);
   ArrayResize(snapshot.positions,index+1);
   snapshot.positions[index].symbol=symbol;
   snapshot.positions[index].magic=magic;
   snapshot.positions[index].type=type;
   snapshot.positions[index].volume=volume;
   snapshot.positions[index].profit=profit;
  }

void AssertCase(const string name,NOAT_ExposureSnapshot &snapshot,
                const ENUM_NOAT_EXPOSURE_STAGE expected_stage,
                const ENUM_NOAT_EXPOSURE_COMPONENT expected_weakest)
  {
   NOAT_ExposureHealth health;
   const bool evaluated=g_engine.Evaluate(snapshot,g_policy,health);
   const bool passed=(evaluated && health.valid && health.final_stage==expected_stage &&
                      health.weakest_component==expected_weakest);
   if(passed)
     {
      g_pass++;
      PrintFormat("[M04C-RC1][TC][PASS] %s score=%.2f stage=%s weakest=%s gross=%.2f net=%.2f imbalance=%.2f concentration=%.2f positions=%d",
                  name,health.overall_score,NOAT_ExposureStageToString(health.final_stage),
                  NOAT_ExposureComponentToString(health.weakest_component),health.gross_lot,
                  health.net_lot,health.imbalance_ratio_pct,health.concentration_ratio_pct,
                  health.total_positions);
     }
   else
     {
      g_fail++;
      PrintFormat("[M04C-RC1][TC][FAIL] %s expected_stage=%s actual_stage=%s expected_weakest=%s actual_weakest=%s score=%.2f reason=%s",
                  name,NOAT_ExposureStageToString(expected_stage),
                  NOAT_ExposureStageToString(health.final_stage),
                  NOAT_ExposureComponentToString(expected_weakest),
                  NOAT_ExposureComponentToString(health.weakest_component),
                  health.overall_score,health.reason);
     }
  }

int OnInit()
  {
   g_policy.SetDefaults();

   NOAT_ExposureSnapshot snapshot;

   // TC01: Flat account.
   snapshot.Reset();
   AssertCase("No positions",snapshot,NOAT_EXPOSURE_STAGE_LOW,NOAT_EXPOSURE_COMPONENT_NONE);

   // TC02: Balanced, diversified and below all first thresholds.
   snapshot.Reset();
   AddPosition(snapshot,"XAUUSD",1001,POSITION_TYPE_BUY,0.40,12.0);
   AddPosition(snapshot,"BTCUSD",1002,POSITION_TYPE_SELL,0.40,-3.0);
   AssertCase("Balanced BUY SELL",snapshot,NOAT_EXPOSURE_STAGE_LOW,NOAT_EXPOSURE_COMPONENT_NONE);

   // TC03: Gross lot enters MODERATE while net and imbalance remain LOW.
   snapshot.Reset();
   AddPosition(snapshot,"XAUUSD",1001,POSITION_TYPE_BUY,1.10,10.0);
   AddPosition(snapshot,"BTCUSD",1002,POSITION_TYPE_SELL,1.10,-5.0);
   AssertCase("Moderate gross exposure",snapshot,NOAT_EXPOSURE_STAGE_MODERATE,NOAT_EXPOSURE_COMPONENT_GROSS_LOT);

   // TC04: 70% directional imbalance -> HIGH.
   snapshot.Reset();
   AddPosition(snapshot,"XAUUSD",1001,POSITION_TYPE_BUY,0.85,5.0);
   AddPosition(snapshot,"BTCUSD",1002,POSITION_TYPE_SELL,0.15,-2.0);
   AssertCase("High imbalance",snapshot,NOAT_EXPOSURE_STAGE_HIGH,NOAT_EXPOSURE_COMPONENT_IMBALANCE);

   // TC05: 85% of exposure concentrated in one symbol -> DANGER.
   snapshot.Reset();
   AddPosition(snapshot,"XAUUSD",1001,POSITION_TYPE_BUY,0.85,4.0);
   AddPosition(snapshot,"BTCUSD",1002,POSITION_TYPE_SELL,0.15,1.0);
   // Neutralize directional imbalance but retain symbol concentration.
   snapshot.positions[0].type=POSITION_TYPE_BUY;
   snapshot.positions[1].type=POSITION_TYPE_SELL;
   snapshot.positions[0].volume=0.85;
   snapshot.positions[1].volume=0.15;
   AssertCase("Symbol concentration",snapshot,NOAT_EXPOSURE_STAGE_DANGER,NOAT_EXPOSURE_COMPONENT_CONCENTRATION);

   // TC06: Gross lot 7.0 -> DANGER, balanced direction and diversified symbols.
   snapshot.Reset();
   AddPosition(snapshot,"XAUUSD",1001,POSITION_TYPE_BUY,1.75,20.0);
   AddPosition(snapshot,"XAUUSD",1001,POSITION_TYPE_SELL,1.75,-10.0);
   AddPosition(snapshot,"BTCUSD",1002,POSITION_TYPE_BUY,1.75,15.0);
   AddPosition(snapshot,"BTCUSD",1002,POSITION_TYPE_SELL,1.75,-8.0);
   AssertCase("Dangerous gross lot",snapshot,NOAT_EXPOSURE_STAGE_DANGER,NOAT_EXPOSURE_COMPONENT_GROSS_LOT);

   // TC07: Gross, net, imbalance and concentration all reach critical territory.
   snapshot.Reset();
   AddPosition(snapshot,"XAUUSD",1001,POSITION_TYPE_BUY,9.00,-100.0);
   AssertCase("Critical combined exposure",snapshot,NOAT_EXPOSURE_STAGE_CRITICAL,NOAT_EXPOSURE_COMPONENT_IMBALANCE);

   if(g_fail==0)
      PrintFormat("[M04C-RC1][FINAL][PASS] pass=%d fail=%d exposure aggregation, scoring, stage and weakest-component classification verified",g_pass,g_fail);
   else
      PrintFormat("[M04C-RC1][FINAL][FAIL] pass=%d fail=%d",g_pass,g_fail);

   return(INIT_SUCCEEDED);
  }

void OnDeinit(const int reason) {}
void OnTick() {}
