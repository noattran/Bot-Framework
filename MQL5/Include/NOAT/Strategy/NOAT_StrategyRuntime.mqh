#ifndef __NOAT_STRATEGY_RUNTIME_MQH__
#define __NOAT_STRATEGY_RUNTIME_MQH__

#include "NOAT_StrategyRegistry.mqh"

struct NOAT_StrategyRuntimeState
  {
   ENUM_NOAT_STRATEGY_LIFECYCLE lifecycle;
   bool initialized;
   bool enabled;
   long evaluation_count;
   long error_count;
   datetime last_evaluation_at;
   string active_strategy_id;
   string last_error;
   NOAT_StrategyResult last_result;

   void Reset()
     {
      lifecycle=NOAT_STRATEGY_LIFECYCLE_CREATED;
      initialized=false;
      enabled=true;
      evaluation_count=0;
      error_count=0;
      last_evaluation_at=0;
      active_strategy_id="";
      last_error="";
      last_result.Reset();
     }
  };

class CNOAT_StrategyRuntime
  {
private:
   CNOAT_StrategyRegistry m_registry;
   NOAT_StrategyRuntimeState m_state;
   NOAT_StrategyInitContext m_init_context;

   bool ValidateResult(const NOAT_StrategyResult &result,string &error) const
     {
      error="";
      if(!result.valid)
        {
         error="RESULT_INVALID";
         return false;
        }

      if(result.decision==NOAT_STRATEGY_DECISION_UNKNOWN)
        {
         error="DECISION_UNKNOWN";
         return false;
        }

      if(result.decision!=NOAT_STRATEGY_DECISION_ALLOW &&
         result.intent!=NOAT_STRATEGY_INTENT_NONE)
        {
         error="NON_ALLOW_DECISION_WITH_INTENT";
         return false;
        }

      if((result.intent==NOAT_STRATEGY_INTENT_OPEN || result.intent==NOAT_STRATEGY_INTENT_ADD) &&
         result.direction==NOAT_STRATEGY_DIRECTION_NONE)
        {
         error="ENTRY_DIRECTION_MISSING";
         return false;
        }

      if(result.requested_volume<0.0)
        {
         error="NEGATIVE_VOLUME";
         return false;
        }

      return true;
     }

public:
   CNOAT_StrategyRuntime()
     {
      m_state.Reset();
      m_init_context.Reset();
     }

   bool RegisterStrategy(INOATStrategy *strategy,string &error)
     {
      if(m_state.initialized)
        {
         error="REGISTER_AFTER_INITIALIZE_NOT_ALLOWED";
         return false;
        }
      return m_registry.Register(strategy,error);
     }

   bool Initialize(const NOAT_StrategyInitContext &context,string &error)
     {
      error="";
      if(m_state.initialized)
        {
         error="RUNTIME_ALREADY_INITIALIZED";
         return false;
        }

      if(!context.IsValid())
        {
         error="INIT_CONTEXT_INVALID";
         m_state.lifecycle=NOAT_STRATEGY_LIFECYCLE_ERROR;
         m_state.last_error=error;
         return false;
        }

      if(m_registry.Count()<=0)
        {
         error="NO_STRATEGY_REGISTERED";
         m_state.lifecycle=NOAT_STRATEGY_LIFECYCLE_ERROR;
         m_state.last_error=error;
         return false;
        }

      m_init_context=context;

      for(int i=0;i<m_registry.Count();i++)
        {
         INOATStrategy *strategy=m_registry.At(i);
         if(strategy==NULL)
            continue;

         if(!strategy.Initialize(context))
           {
            const NOAT_StrategyIdentity identity=strategy.Identity();
            error="STRATEGY_INITIALIZE_FAILED:"+identity.strategy_id;
            m_state.lifecycle=NOAT_STRATEGY_LIFECYCLE_ERROR;
            m_state.last_error=error;
            return false;
           }
        }

      m_state.initialized=true;
      m_state.lifecycle=NOAT_STRATEGY_LIFECYCLE_INITIALIZED;
      m_state.last_error="";
      return true;
     }

   bool Start(string &error)
     {
      error="";
      if(!m_state.initialized)
        {
         error="RUNTIME_NOT_INITIALIZED";
         return false;
        }
      if(!m_state.enabled)
        {
         error="RUNTIME_DISABLED";
         return false;
        }
      m_state.lifecycle=NOAT_STRATEGY_LIFECYCLE_RUNNING;
      return true;
     }

   void SetEnabled(const bool enabled)
     {
      m_state.enabled=enabled;
      if(!enabled && m_state.lifecycle==NOAT_STRATEGY_LIFECYCLE_RUNNING)
         m_state.lifecycle=NOAT_STRATEGY_LIFECYCLE_SUSPENDED;
      else if(enabled && m_state.initialized && m_state.lifecycle==NOAT_STRATEGY_LIFECYCLE_SUSPENDED)
         m_state.lifecycle=NOAT_STRATEGY_LIFECYCLE_RUNNING;
     }

   bool Evaluate(const string strategy_id,
                 const NOAT_StrategyContext &context,
                 NOAT_StrategyResult &result)
     {
      result.Reset();

      if(m_state.lifecycle!=NOAT_STRATEGY_LIFECYCLE_RUNNING || !m_state.enabled)
        {
         result.valid=true;
         result.decision=NOAT_STRATEGY_DECISION_BLOCK;
         result.intent=NOAT_STRATEGY_INTENT_NONE;
         result.reason="RUNTIME_NOT_RUNNING";
         result.AddTrace("RUNTIME","BLOCK","RUNTIME_NOT_RUNNING");
         m_state.last_result=result;
         return false;
        }

      if(!context.IsValid())
        {
         result.valid=true;
         result.decision=NOAT_STRATEGY_DECISION_BLOCK;
         result.intent=NOAT_STRATEGY_INTENT_NONE;
         result.reason="CONTEXT_INVALID";
         result.AddTrace("CONTEXT","BLOCK","CONTEXT_INVALID");
         m_state.error_count++;
         m_state.last_error="CONTEXT_INVALID";
         m_state.last_result=result;
         return false;
        }

      INOATStrategy *strategy=m_registry.Find(strategy_id);
      if(strategy==NULL)
        {
         result.valid=true;
         result.decision=NOAT_STRATEGY_DECISION_BLOCK;
         result.intent=NOAT_STRATEGY_INTENT_NONE;
         result.reason="STRATEGY_NOT_FOUND:"+strategy_id;
         result.AddTrace("REGISTRY","BLOCK",result.reason);
         m_state.error_count++;
         m_state.last_error=result.reason;
         m_state.last_result=result;
         return false;
        }

      m_state.active_strategy_id=strategy_id;
      m_state.evaluation_count++;
      m_state.last_evaluation_at=context.server_time;

      if(!strategy.Evaluate(context,result))
        {
         result.Reset();
         result.valid=true;
         result.decision=NOAT_STRATEGY_DECISION_BLOCK;
         result.intent=NOAT_STRATEGY_INTENT_NONE;
         result.reason="STRATEGY_EVALUATE_FAILED:"+strategy_id;
         result.AddTrace("STRATEGY","BLOCK",result.reason);
         m_state.error_count++;
         m_state.last_error=result.reason;
         m_state.last_result=result;
         return false;
        }

      string validation_error="";
      if(!ValidateResult(result,validation_error))
        {
         result.Reset();
         result.valid=true;
         result.decision=NOAT_STRATEGY_DECISION_BLOCK;
         result.intent=NOAT_STRATEGY_INTENT_NONE;
         result.reason="RESULT_VALIDATION_FAILED:"+validation_error;
         result.AddTrace("VALIDATOR","BLOCK",validation_error);
         m_state.error_count++;
         m_state.last_error=result.reason;
         m_state.last_result=result;
         return false;
        }

      m_state.last_error="";
      m_state.last_result=result;
      return true;
     }

   void BroadcastTradeEvent(const NOAT_TradeEvent &event)
     {
      for(int i=0;i<m_registry.Count();i++)
        {
         INOATStrategy *strategy=m_registry.At(i);
         if(strategy!=NULL)
            strategy.OnTradeEvent(event);
        }
     }

   void ResetAll(const ENUM_NOAT_RESET_REASON reason)
     {
      for(int i=0;i<m_registry.Count();i++)
        {
         INOATStrategy *strategy=m_registry.At(i);
         if(strategy!=NULL)
            strategy.Reset(reason);
        }
      m_state.last_result.Reset();
      m_state.last_error="";
     }

   void Shutdown()
     {
      for(int i=0;i<m_registry.Count();i++)
        {
         INOATStrategy *strategy=m_registry.At(i);
         if(strategy!=NULL)
            strategy.Shutdown();
        }
      m_state.lifecycle=NOAT_STRATEGY_LIFECYCLE_STOPPED;
      m_state.initialized=false;
      m_state.active_strategy_id="";
     }

   const NOAT_StrategyRuntimeState GetState() const
     {
      return m_state;
     }

   int StrategyCount() const
     {
      return m_registry.Count();
     }
  };

#endif
