#ifndef __NOAT_STATISTIC_ROW_MQH__
#define __NOAT_STATISTIC_ROW_MQH__

#include "NOAT_ComponentBase.mqh"
#include "../Widgets/NOAT_ValueWidget.mqh"

class CNOAT_StatisticRow : public CNOAT_ComponentBase
{
private:
   CNOAT_ValueWidget m_value;

public:
   bool Initialize(const string id,
                   const string label,
                   const double value,
                   const string unit="")
   {
      if(!CNOAT_ComponentBase::Initialize(id,NOAT_COMPONENT_STATISTIC_ROW))
         return false;

      if(!m_value.Initialize(id+"_VALUE",label))
         return false;

      m_value.SetUnit(unit);
      m_value.SetValue(value);
      return true;
   }

   virtual bool Shutdown(void)
   {
      m_value.Shutdown();
      return CNOAT_ComponentBase::Shutdown();
   }

   bool SetRect(const int x,const int y,const int width,const int height)
   {
      if(!CNOAT_ComponentBase::SetRect(x,y,width,height))
         return false;

      m_value.SetRect(x,y,width,height);
      return true;
   }

   bool SetValue(const double value)
   {
      if(!m_value.SetValue(value))
         return false;
      return Touch();
   }

   CNOAT_ValueWidget *ValueWidget(void){ return &m_value; }
};

#endif
