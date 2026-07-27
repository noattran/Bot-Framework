#ifndef __NOAT_DASHBOARD_DATA_BINDING_MQH__
#define __NOAT_DASHBOARD_DATA_BINDING_MQH__

#include "NOAT_FrameworkStateAdapter.mqh"
#include "../../Presentation/Dashboard/Components/NOAT_ComponentLibrary.mqh"

#define NOAT_BINDING_MAX 128

enum ENUM_NOAT_BINDING_TYPE
{
   NOAT_BINDING_UNKNOWN=0,
   NOAT_BINDING_DOUBLE,
   NOAT_BINDING_INT,
   NOAT_BINDING_STRING,
   NOAT_BINDING_STATUS
};

enum ENUM_NOAT_STATE_FIELD
{
   NOAT_FIELD_SPREAD=0,
   NOAT_FIELD_ATR,
   NOAT_FIELD_FLOATING_PNL,
   NOAT_FIELD_BALANCE,
   NOAT_FIELD_EQUITY,
   NOAT_FIELD_DRAWDOWN,
   NOAT_FIELD_RISK_LOAD,
   NOAT_FIELD_MAX_FLOAT_LOST,
   NOAT_FIELD_BUY_COUNT,
   NOAT_FIELD_SELL_COUNT,
   NOAT_FIELD_TREND,
   NOAT_FIELD_DECISION_STATUS
};

struct SNOAT_BindingEntry
{
   string id;
   ENUM_NOAT_BINDING_TYPE type;
   ENUM_NOAT_STATE_FIELD field;
   CNOAT_ComponentBase *component;
   double last_double;
   int last_int;
   string last_string;
   bool initialized;
};

class CNOAT_DashboardDataBinding
{
private:
   bool m_initialized;
   SNOAT_BindingEntry m_entries[];
   ulong m_update_count;
   ulong m_skip_count;
   string m_last_error;

   double ReadDouble(const SNOAT_DashboardState &state,const ENUM_NOAT_STATE_FIELD field)
   {
      switch(field)
      {
         case NOAT_FIELD_SPREAD: return state.spread_points;
         case NOAT_FIELD_ATR: return state.atr;
         case NOAT_FIELD_FLOATING_PNL: return state.floating_pnl;
         case NOAT_FIELD_BALANCE: return state.balance;
         case NOAT_FIELD_EQUITY: return state.equity;
         case NOAT_FIELD_DRAWDOWN: return state.drawdown_percent;
         case NOAT_FIELD_RISK_LOAD: return state.risk_load_percent;
         case NOAT_FIELD_MAX_FLOAT_LOST: return state.max_float_lost;
         default: return 0.0;
      }
   }

   int ReadInt(const SNOAT_DashboardState &state,const ENUM_NOAT_STATE_FIELD field)
   {
      switch(field)
      {
         case NOAT_FIELD_BUY_COUNT: return state.buy_count;
         case NOAT_FIELD_SELL_COUNT: return state.sell_count;
         case NOAT_FIELD_DECISION_STATUS: return state.decision_status;
         default: return 0;
      }
   }

   string ReadString(const SNOAT_DashboardState &state,const ENUM_NOAT_STATE_FIELD field)
   {
      switch(field)
      {
         case NOAT_FIELD_TREND: return state.trend;
         default: return "";
      }
   }

public:
   CNOAT_DashboardDataBinding(void)
   {
      m_initialized=false;
      ArrayResize(m_entries,0);
      m_update_count=0;
      m_skip_count=0;
      m_last_error="";
   }

   bool Initialize(void)
   {
      if(m_initialized) return false;
      ArrayResize(m_entries,0);
      m_update_count=0;
      m_skip_count=0;
      m_last_error="";
      m_initialized=true;
      return true;
   }

   bool Shutdown(void)
   {
      ArrayResize(m_entries,0);
      m_initialized=false;
      m_update_count=0;
      m_skip_count=0;
      m_last_error="";
      return true;
   }

   bool BindMetric(const string id,
                   CNOAT_MetricCard &component,
                   const ENUM_NOAT_STATE_FIELD field)
   {
      if(!m_initialized || ArraySize(m_entries)>=NOAT_BINDING_MAX)
         return false;

      const int count=ArraySize(m_entries);
      if(ArrayResize(m_entries,count+1)!=(count+1))
         return false;

      m_entries[count].id=id;
      m_entries[count].type=NOAT_BINDING_DOUBLE;
      m_entries[count].field=field;
      m_entries[count].component=GetPointer(component);
      m_entries[count].last_double=0.0;
      m_entries[count].last_int=0;
      m_entries[count].last_string="";
      m_entries[count].initialized=false;
      return true;
   }

   bool BindStatistic(const string id,
                      CNOAT_StatisticRow &component,
                      const ENUM_NOAT_STATE_FIELD field)
   {
      if(!m_initialized || ArraySize(m_entries)>=NOAT_BINDING_MAX)
         return false;

      const int count=ArraySize(m_entries);
      if(ArrayResize(m_entries,count+1)!=(count+1))
         return false;

      m_entries[count].id=id;
      m_entries[count].type=
         (field==NOAT_FIELD_BUY_COUNT || field==NOAT_FIELD_SELL_COUNT)
         ? NOAT_BINDING_INT
         : NOAT_BINDING_DOUBLE;
      m_entries[count].field=field;
      m_entries[count].component=GetPointer(component);
      m_entries[count].initialized=false;
      return true;
   }

   bool BindProgress(const string id,
                     CNOAT_ProgressCard &component,
                     const ENUM_NOAT_STATE_FIELD field)
   {
      if(!m_initialized || ArraySize(m_entries)>=NOAT_BINDING_MAX)
         return false;

      const int count=ArraySize(m_entries);
      if(ArrayResize(m_entries,count+1)!=(count+1))
         return false;

      m_entries[count].id=id;
      m_entries[count].type=NOAT_BINDING_DOUBLE;
      m_entries[count].field=field;
      m_entries[count].component=GetPointer(component);
      m_entries[count].initialized=false;
      return true;
   }

   bool BindStatus(const string id,
                   CNOAT_StatusCard &component)
   {
      if(!m_initialized || ArraySize(m_entries)>=NOAT_BINDING_MAX)
         return false;

      const int count=ArraySize(m_entries);
      if(ArrayResize(m_entries,count+1)!=(count+1))
         return false;

      m_entries[count].id=id;
      m_entries[count].type=NOAT_BINDING_STATUS;
      m_entries[count].field=NOAT_FIELD_DECISION_STATUS;
      m_entries[count].component=GetPointer(component);
      m_entries[count].initialized=false;
      return true;
   }

   bool Update(const SNOAT_DashboardState &state)
   {
      if(!m_initialized)
      {
         m_last_error="DataBinding is not initialized";
         return false;
      }

      for(int i=0;i<ArraySize(m_entries);i++)
      {
         if(m_entries[i].component==NULL)
            continue;

         if(m_entries[i].type==NOAT_BINDING_DOUBLE)
         {
            const double value=ReadDouble(state,m_entries[i].field);

            if(m_entries[i].initialized && m_entries[i].last_double==value)
            {
               m_skip_count++;
               continue;
            }

            if(m_entries[i].component.Type()==NOAT_COMPONENT_METRIC_CARD)
               ((CNOAT_MetricCard*)m_entries[i].component).SetValue(value);
            else if(m_entries[i].component.Type()==NOAT_COMPONENT_PROGRESS_CARD)
               ((CNOAT_ProgressCard*)m_entries[i].component).SetValue(value);
            else if(m_entries[i].component.Type()==NOAT_COMPONENT_STATISTIC_ROW)
               ((CNOAT_StatisticRow*)m_entries[i].component).SetValue(value);

            m_entries[i].last_double=value;
            m_entries[i].initialized=true;
            m_update_count++;
         }
         else if(m_entries[i].type==NOAT_BINDING_INT)
         {
            const int value=ReadInt(state,m_entries[i].field);

            if(m_entries[i].initialized && m_entries[i].last_int==value)
            {
               m_skip_count++;
               continue;
            }

            if(m_entries[i].component.Type()==NOAT_COMPONENT_STATISTIC_ROW)
               ((CNOAT_StatisticRow*)m_entries[i].component).SetValue((double)value);

            m_entries[i].last_int=value;
            m_entries[i].initialized=true;
            m_update_count++;
         }
         else if(m_entries[i].type==NOAT_BINDING_STATUS)
         {
            const int status=state.decision_status;
            const string text=state.decision_reason;

            if(m_entries[i].initialized &&
               m_entries[i].last_int==status &&
               m_entries[i].last_string==text)
            {
               m_skip_count++;
               continue;
            }

            ((CNOAT_StatusCard*)m_entries[i].component).SetStatus(
               (ENUM_NOAT_STATUS_CODE)status,
               text
            );

            m_entries[i].last_int=status;
            m_entries[i].last_string=text;
            m_entries[i].initialized=true;
            m_update_count++;
         }
      }

      m_last_error="";
      return true;
   }

   int BindingCount(void){ return ArraySize(m_entries); }
   ulong UpdateCount(void){ return m_update_count; }
   ulong SkipCount(void){ return m_skip_count; }
   string LastError(void){ return m_last_error; }
};

#endif
