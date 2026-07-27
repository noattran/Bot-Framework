#ifndef __NOAT_TITLE_CARD_MQH__
#define __NOAT_TITLE_CARD_MQH__

#include "NOAT_ComponentBase.mqh"
#include "../Widgets/NOAT_LabelWidget.mqh"

class CNOAT_TitleCard : public CNOAT_ComponentBase
{
private:
   CNOAT_LabelWidget m_title;
   CNOAT_LabelWidget m_subtitle;

public:
   bool Initialize(const string id,
                   const string title,
                   const string subtitle="")
   {
      if(!CNOAT_ComponentBase::Initialize(id,NOAT_COMPONENT_TITLE_CARD))
         return false;

      if(!m_title.Initialize(id+"_TITLE",title))
         return false;

      if(!m_subtitle.Initialize(id+"_SUBTITLE",subtitle))
         return false;

      m_title.SetBold(true);
      m_title.SetFontSize(14);
      m_title.SetColorToken("TEXT_ACCENT");

      m_subtitle.SetFontSize(9);
      m_subtitle.SetColorToken("TEXT_MUTED");

      return true;
   }

   virtual bool Shutdown(void)
   {
      m_title.Shutdown();
      m_subtitle.Shutdown();
      return CNOAT_ComponentBase::Shutdown();
   }

   bool SetRect(const int x,const int y,const int width,const int height)
   {
      if(!CNOAT_ComponentBase::SetRect(x,y,width,height))
         return false;

      const int title_height=MathMax(20,height*60/100);
      const int subtitle_height=MathMax(0,height-title_height);

      m_title.SetRect(x,y,width,title_height);
      m_subtitle.SetRect(x,y+title_height,width,subtitle_height);
      return true;
   }

   bool SetTitle(const string title)
   {
      if(!m_title.SetText(title))
         return false;
      return Touch();
   }

   bool SetSubtitle(const string subtitle)
   {
      if(!m_subtitle.SetText(subtitle))
         return false;
      return Touch();
   }

   CNOAT_LabelWidget *TitleWidget(void){ return &m_title; }
   CNOAT_LabelWidget *SubtitleWidget(void){ return &m_subtitle; }
};

#endif
