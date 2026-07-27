#ifndef __NOAT_PROGRESS_CARD_MQH__
#define __NOAT_PROGRESS_CARD_MQH__

#include "NOAT_ComponentBase.mqh"
#include "../Widgets/NOAT_LabelWidget.mqh"
#include "../Widgets/NOAT_ProgressWidget.mqh"

class CNOAT_ProgressCard : public CNOAT_ComponentBase
{
private:
   CNOAT_LabelWidget m_title;
   CNOAT_ProgressWidget m_progress;

public:
   bool Initialize(const string id,
                   const string title,
                   const double minimum,
                   const double maximum,
                   const double value)
   {
      if(!CNOAT_ComponentBase::Initialize(id,NOAT_COMPONENT_PROGRESS_CARD))
         return false;

      if(!m_title.Initialize(id+"_TITLE",title))
         return false;

      if(!m_progress.Initialize(id+"_PROGRESS"))
         return false;

      m_title.SetBold(true);
      m_title.SetFontSize(10);
      m_title.SetColorToken("TEXT_PRIMARY");

      m_progress.SetRange(minimum,maximum);
      m_progress.SetValue(value);
      return true;
   }

   virtual bool Shutdown(void)
   {
      m_title.Shutdown();
      m_progress.Shutdown();
      return CNOAT_ComponentBase::Shutdown();
   }

   bool SetRect(const int x,const int y,const int width,const int height)
   {
      if(!CNOAT_ComponentBase::SetRect(x,y,width,height))
         return false;

      const int title_height=MathMax(18,height*35/100);
      m_title.SetRect(x,y,width,title_height);
      m_progress.SetRect(x,y+title_height,width,MathMax(0,height-title_height));
      return true;
   }

   bool SetValue(const double value)
   {
      if(!m_progress.SetValue(value))
         return false;
      return Touch();
   }

   CNOAT_LabelWidget *TitleWidget(void){ return &m_title; }
   CNOAT_ProgressWidget *ProgressWidget(void){ return &m_progress; }
};

#endif
