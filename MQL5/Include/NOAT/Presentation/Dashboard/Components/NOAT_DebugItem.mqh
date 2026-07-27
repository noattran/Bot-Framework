#ifndef __NOAT_DEBUG_ITEM_MQH__
#define __NOAT_DEBUG_ITEM_MQH__

#include "NOAT_ComponentBase.mqh"
#include "../Widgets/NOAT_LabelWidget.mqh"
#include "../Widgets/NOAT_StatusWidget.mqh"

class CNOAT_DebugItem : public CNOAT_ComponentBase
{
private:
   CNOAT_LabelWidget m_rule;
   CNOAT_StatusWidget m_result;

public:
   bool Initialize(const string id,
                   const string rule,
                   const ENUM_NOAT_STATUS_CODE status,
                   const string reason)
   {
      if(!CNOAT_ComponentBase::Initialize(id,NOAT_COMPONENT_DEBUG_ITEM))
         return false;

      if(!m_rule.Initialize(id+"_RULE",rule))
         return false;

      if(!m_result.Initialize(id+"_RESULT",reason))
         return false;

      m_rule.SetFontSize(9);
      m_rule.SetColorToken("TEXT_MUTED");
      m_result.SetStatus(status);
      return true;
   }

   virtual bool Shutdown(void)
   {
      m_rule.Shutdown();
      m_result.Shutdown();
      return CNOAT_ComponentBase::Shutdown();
   }

   bool SetRect(const int x,const int y,const int width,const int height)
   {
      if(!CNOAT_ComponentBase::SetRect(x,y,width,height))
         return false;

      const int left_width=width*40/100;
      m_rule.SetRect(x,y,left_width,height);
      m_result.SetRect(x+left_width,y,width-left_width,height);
      return true;
   }

   CNOAT_LabelWidget *RuleWidget(void){ return &m_rule; }
   CNOAT_StatusWidget *ResultWidget(void){ return &m_result; }
};

#endif
