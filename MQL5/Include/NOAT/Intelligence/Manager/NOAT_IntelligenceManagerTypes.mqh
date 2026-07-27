#ifndef __NOAT_INTELLIGENCE_MANAGER_TYPES_MQH__
#define __NOAT_INTELLIGENCE_MANAGER_TYPES_MQH__

#include "../Exposure/NOAT_ExposureTypes.mqh"
#include "../Stress/NOAT_StressTypes.mqh"

#define NOAT_INTELLIGENCE_MANAGER_SCHEMA_VERSION 1

enum ENUM_NOAT_INTELLIGENCE_DECISION
  {
   NOAT_INTELLIGENCE_DECISION_ALLOW          = 0,
   NOAT_INTELLIGENCE_DECISION_WAIT           = 1,
   NOAT_INTELLIGENCE_DECISION_REDUCE         = 2,
   NOAT_INTELLIGENCE_DECISION_BLOCK          = 3,
   NOAT_INTELLIGENCE_DECISION_EMERGENCY_STOP = 4,
   NOAT_INTELLIGENCE_DECISION_UNKNOWN        = 5
  };

string NOAT_IntelligenceDecisionToString(const ENUM_NOAT_INTELLIGENCE_DECISION decision)
  {
   switch(decision)
     {
      case NOAT_INTELLIGENCE_DECISION_ALLOW:          return "ALLOW";
      case NOAT_INTELLIGENCE_DECISION_WAIT:           return "WAIT";
      case NOAT_INTELLIGENCE_DECISION_REDUCE:         return "REDUCE";
      case NOAT_INTELLIGENCE_DECISION_BLOCK:          return "BLOCK";
      case NOAT_INTELLIGENCE_DECISION_EMERGENCY_STOP: return "EMERGENCY_STOP";
      default:                                        return "UNKNOWN";
     }
  }

struct NOAT_IntelligenceManagerPolicy
  {
   bool block_on_invalid_input;
   bool block_scaling_from_exposure_high;
   bool block_new_entry_from_exposure_danger;
   bool emergency_from_exposure_critical;

   void SetDefaults()
     {
      block_on_invalid_input=true;
      block_scaling_from_exposure_high=true;
      block_new_entry_from_exposure_danger=true;
      emergency_from_exposure_critical=false;
     }
  };

struct NOAT_UnifiedIntelligence
  {
   int schema_version;
   bool valid;

   NOAT_ExposureHealth exposure;
   NOAT_StressHealth stress;

   ENUM_NOAT_INTELLIGENCE_DECISION decision;
   bool allow_new_entry;
   bool allow_scaling;
   bool reduce_exposure;
   bool emergency_stop;

   string primary_source;
   string reason;

   void Reset()
     {
      schema_version=NOAT_INTELLIGENCE_MANAGER_SCHEMA_VERSION;
      valid=false;
      exposure.Reset();
      stress.Reset();
      decision=NOAT_INTELLIGENCE_DECISION_UNKNOWN;
      allow_new_entry=false;
      allow_scaling=false;
      reduce_exposure=false;
      emergency_stop=false;
      primary_source="NONE";
      reason="NOT_EVALUATED";
     }
  };

#endif
