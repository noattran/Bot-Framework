#ifndef __NOAT_DECISION_ITEM_MQH__
#define __NOAT_DECISION_ITEM_MQH__

#include "NOAT_ComponentBase.mqh"
#include "../Widgets/NOAT_LabelWidget.mqh"
#include "../Widgets/NOAT_StatusWidget.mqh"

class CNOAT_DecisionItem : public CNOAT_ComponentBase
{
private:
   CNOAT_LabelWidget m_timestamp;
   CNOAT_StatusWidget m_decision;

public:
   bool Initialize(const string id,
                   const string timestamp,
                   const ENUM_NOAT_STATUS_CODE status,
                   const string reason)
   {
      if(!CNOAT_ComponentBase::Initialize(id,NOAT_COMPONENT_DECISION_ITEM))
         return false;

      if(!m_timestamp.Initialize(id+"_TIME",timestamp))
         return false;

      if(!m_decision.Initialize(id+"_DECISION",reason))
         return false;

      m_timestamp.SetFontSize(8);
      m_timestamp.SetColorToken("TEXT_MUTED");
      m_decision.SetStatus(status);
      return true;
   }

   virtual bool Shutdown(void)
   {
      m_timestamp.Shutdown();
      m_decision.Shutdown();
      return CNOAT_ComponentBase::Shutdown();
   }

   bool SetRect(const int x,const int y,const int width,const int height)
   {
      if(!CNOAT_ComponentBase::SetRect(x,y,width,height))
         return false;

      const int time_width=width*25/100;
      m_timestamp.SetRect(x,y,time_width,height);
      m_decision.SetRect(x+time_width,y,width-time_width,height);
      return true;
   }

   CNOAT_LabelWidget *TimestampWidget(void){ return &m_timestamp; }
   CNOAT_StatusWidget *DecisionWidget(void){ return &m_decision; }
};

#endif
