#ifndef __NOAT_STATUS_CARD_MQH__
#define __NOAT_STATUS_CARD_MQH__

#include "NOAT_ComponentBase.mqh"
#include "../Widgets/NOAT_LabelWidget.mqh"
#include "../Widgets/NOAT_StatusWidget.mqh"

class CNOAT_StatusCard : public CNOAT_ComponentBase
{
private:
   CNOAT_LabelWidget m_title;
   CNOAT_StatusWidget m_status;

public:
   bool Initialize(const string id,
                   const string title,
                   const ENUM_NOAT_STATUS_CODE status,
                   const string message="")
   {
      if(!CNOAT_ComponentBase::Initialize(id,NOAT_COMPONENT_STATUS_CARD))
         return false;

      if(!m_title.Initialize(id+"_TITLE",title))
         return false;

      if(!m_status.Initialize(id+"_STATUS",message))
         return false;

      m_title.SetBold(true);
      m_title.SetFontSize(10);
      m_title.SetColorToken("TEXT_PRIMARY");

      m_status.SetStatus(status);
      return true;
   }

   virtual bool Shutdown(void)
   {
      m_title.Shutdown();
      m_status.Shutdown();
      return CNOAT_ComponentBase::Shutdown();
   }

   bool SetRect(const int x,const int y,const int width,const int height)
   {
      if(!CNOAT_ComponentBase::SetRect(x,y,width,height))
         return false;

      const int title_height=MathMax(18,height*30/100);
      m_title.SetRect(x,y,width,title_height);
      m_status.SetRect(x,y+title_height,width,MathMax(0,height-title_height));
      return true;
   }

   bool SetStatus(const ENUM_NOAT_STATUS_CODE status,
                  const string message="")
   {
      if(!m_status.SetStatus(status))
         return false;

      if(!m_status.SetMessage(message))
         return false;

      return Touch();
   }

   CNOAT_LabelWidget *TitleWidget(void){ return &m_title; }
   CNOAT_StatusWidget *StatusWidget(void){ return &m_status; }
};

#endif
