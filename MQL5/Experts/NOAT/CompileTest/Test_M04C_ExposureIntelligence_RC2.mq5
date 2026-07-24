#property strict
#property version "1.602"

#include "../../../Include/NOAT/Intelligence/Exposure/NOAT_ExposureIntelligenceEngine.mqh"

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
   health.Reset();

   const bool evaluated=g_engine.Evaluate(snapshot,g_policy,health);
   const bool passed=(evaluated &&
                      health.valid &&
                      health.final_stage==expected_stage &&
                      health.weakest_component==expected_weakest);

   // Copy struct members into primitive locals before logging. This avoids
   // MetaEditor parser errors when member expressions are passed directly
   // into variadic Print/PrintFormat calls.
   const double overall_score=health.overall_score;
   const double gross_lot=health.gross_lot;
   const double net_lot=health.net_lot;
   const double imbalance_pct=health.imbalance_ratio_pct;
   const double concentration_pct=health.concentration_ratio_pct;
   const int total_positions=health.total_positions;
   const ENUM_NOAT_EXPOSURE_STAGE actual_stage=health.final_stage;
   const ENUM_NOAT_EXPOSURE_COMPONENT actual_weakest=health.weakest_component;
   const string reason=health.reason;

   const string expected_stage_text=NOAT_ExposureStageToString(expected_stage);
   const string actual_stage_text=NOAT_ExposureStageToString(actual_stage);
   const string expected_weakest_text=NOAT_ExposureComponentToString(expected_weakest);
   const string actual_weakest_text=NOAT_ExposureComponentToString(actual_weakest);

   if(passed)
     {
      g_pass++;
      string pass_log="[M04C-RC2][TC][PASS] ";
      pass_log+=name;
      pass_log+=" score="+DoubleToString(overall_score,2);
      pass_log+=" stage="+actual_stage_text;
      pass_log+=" weakest="+actual_weakest_text;
      Print(pass_log);

      string data_log="[M04C-RC2][DATA] gross=";
      data_log+=DoubleToString(gross_lot,2);
      data_log+=" net="+DoubleToString(net_lot,2);
      data_log+=" imbalance="+DoubleToString(imbalance_pct,2);
      data_log+=" concentration="+DoubleToString(concentration_pct,2);
      data_log+=" positions="+IntegerToString(total_positions);
      Print(data_log);
     }
   else
     {
      g_fail++;
      string fail_log="[M04C-RC2][TC][FAIL] ";
      fail_log+=name;
      fail_log+=" expected_stage="+expected_stage_text;
      fail_log+=" actual_stage="+actual_stage_text;
      Print(fail_log);

      string detail_log="[M04C-RC2][DETAIL] expected_weakest=";
      detail_log+=expected_weakest_text;
      detail_log+=" actual_weakest="+actual_weakest_text;
      detail_log+=" score="+DoubleToString(overall_score,2);
      detail_log+=" reason="+reason;
      Print(detail_log);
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

   // TC04: 70% directional imbalance with diversified symbols -> HIGH.
   snapshot.Reset();
   AddPosition(snapshot,"XAUUSD",1001,POSITION_TYPE_BUY,0.425,5.0);
   AddPosition(snapshot,"EURUSD",1002,POSITION_TYPE_BUY,0.425,2.0);
   AddPosition(snapshot,"BTCUSD",1003,POSITION_TYPE_SELL,0.075,-2.0);
   AddPosition(snapshot,"GBPUSD",1004,POSITION_TYPE_SELL,0.075,-1.0);
   AssertCase("High imbalance",snapshot,NOAT_EXPOSURE_STAGE_HIGH,NOAT_EXPOSURE_COMPONENT_IMBALANCE);

   // TC05: Balanced direction with 85% concentrated in one symbol -> DANGER.
   snapshot.Reset();
   AddPosition(snapshot,"XAUUSD",1001,POSITION_TYPE_BUY,0.425,4.0);
   AddPosition(snapshot,"XAUUSD",1001,POSITION_TYPE_SELL,0.425,-1.0);
   AddPosition(snapshot,"BTCUSD",1002,POSITION_TYPE_BUY,0.075,1.0);
   AddPosition(snapshot,"BTCUSD",1002,POSITION_TYPE_SELL,0.075,-0.5);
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
      PrintFormat("[M04C-RC2][FINAL][PASS] pass=%d fail=%d exposure aggregation, scoring, stage and weakest-component classification verified",g_pass,g_fail);
   else
      PrintFormat("[M04C-RC2][FINAL][FAIL] pass=%d fail=%d",g_pass,g_fail);

   return(INIT_SUCCEEDED);
  }

void OnDeinit(const int reason) {}
void OnTick() {}
