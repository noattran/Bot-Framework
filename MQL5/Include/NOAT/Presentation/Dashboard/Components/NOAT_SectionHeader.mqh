#ifndef __NOAT_SECTION_HEADER_MQH__
#define __NOAT_SECTION_HEADER_MQH__

#include "NOAT_ComponentBase.mqh"
#include "../Widgets/NOAT_LabelWidget.mqh"

class CNOAT_SectionHeader : public CNOAT_ComponentBase
{
private:
   CNOAT_LabelWidget m_label;

public:
   bool Initialize(const string id,const string text)
   {
      if(!CNOAT_ComponentBase::Initialize(id,NOAT_COMPONENT_SECTION_HEADER))
         return false;

      if(!m_label.Initialize(id+"_LABEL",text))
         return false;

      m_label.SetBold(true);
      m_label.SetFontSize(11);
      m_label.SetColorToken("TEXT_ACCENT");
      return true;
   }

   virtual bool Shutdown(void)
   {
      m_label.Shutdown();
      return CNOAT_ComponentBase::Shutdown();
   }

   bool SetRect(const int x,const int y,const int width,const int height)
   {
      if(!CNOAT_ComponentBase::SetRect(x,y,width,height))
         return false;

      m_label.SetRect(x,y,width,height);
      return true;
   }

   CNOAT_LabelWidget *LabelWidget(void){ return &m_label; }
};

#endif
