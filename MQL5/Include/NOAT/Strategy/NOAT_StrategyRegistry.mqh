#ifndef __NOAT_STRATEGY_REGISTRY_MQH__
#define __NOAT_STRATEGY_REGISTRY_MQH__

#include "NOAT_IStrategy.mqh"

#define NOAT_STRATEGY_REGISTRY_CAPACITY 32

class CNOAT_StrategyRegistry
  {
private:
   INOATStrategy *m_items[NOAT_STRATEGY_REGISTRY_CAPACITY];
   int m_count;

   int FindIndexInternal(const string strategy_id) const
     {
      for(int i=0;i<m_count;i++)
        {
         if(m_items[i]==NULL)
            continue;
         const NOAT_StrategyIdentity identity=m_items[i].Identity();
         if(identity.strategy_id==strategy_id)
            return i;
        }
      return -1;
     }

public:
   CNOAT_StrategyRegistry()
     {
      m_count=0;
      for(int i=0;i<NOAT_STRATEGY_REGISTRY_CAPACITY;i++)
         m_items[i]=NULL;
     }

   int Count() const
     {
      return m_count;
     }

   bool Register(INOATStrategy *strategy,string &error)
     {
      error="";
      if(strategy==NULL)
        {
         error="STRATEGY_NULL";
         return false;
        }

      const NOAT_StrategyIdentity identity=strategy.Identity();
      if(!identity.IsValid())
        {
         error="STRATEGY_IDENTITY_INVALID";
         return false;
        }

      if(FindIndexInternal(identity.strategy_id)>=0)
        {
         error="STRATEGY_ID_DUPLICATED:"+identity.strategy_id;
         return false;
        }

      if(m_count>=NOAT_STRATEGY_REGISTRY_CAPACITY)
        {
         error="REGISTRY_CAPACITY_REACHED";
         return false;
        }

      m_items[m_count]=strategy;
      m_count++;
      return true;
     }

   bool Unregister(const string strategy_id)
     {
      const int index=FindIndexInternal(strategy_id);
      if(index<0)
         return false;

      for(int i=index;i<m_count-1;i++)
         m_items[i]=m_items[i+1];

      m_count--;
      m_items[m_count]=NULL;
      return true;
     }

   INOATStrategy *Find(const string strategy_id) const
     {
      const int index=FindIndexInternal(strategy_id);
      if(index<0)
         return NULL;
      return m_items[index];
     }

   INOATStrategy *At(const int index) const
     {
      if(index<0 || index>=m_count)
         return NULL;
      return m_items[index];
     }

   void Clear()
     {
      for(int i=0;i<NOAT_STRATEGY_REGISTRY_CAPACITY;i++)
         m_items[i]=NULL;
      m_count=0;
     }
  };

#endif
