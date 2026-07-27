#ifndef __NOAT_METRIC_CARD_MQH__
#define __NOAT_METRIC_CARD_MQH__

#include "NOAT_ComponentBase.mqh"
#include "../Widgets/NOAT_LabelWidget.mqh"
#include "../Widgets/NOAT_ValueWidget.mqh"

class CNOAT_MetricCard : public CNOAT_ComponentBase
{
private:
   CNOAT_LabelWidget m_caption;
   CNOAT_ValueWidget m_value;

public:
   bool Initialize(const string id,
                   const string caption,
                   const double value=0.0,
                   const string unit="")
   {
      if(!CNOAT_ComponentBase::Initialize(id,NOAT_COMPONENT_METRIC_CARD))
         return false;

      if(!m_caption.Initialize(id+"_CAPTION",caption))
         return false;

      if(!m_value.Initialize(id+"_VALUE",""))
         return false;

      m_caption.SetFontSize(9);
      m_caption.SetColorToken("TEXT_MUTED");

      m_value.SetDecimals(2);
      m_value.SetUnit(unit);
      m_value.SetValue(value);
      m_value.SetColorToken("TEXT_SUCCESS");

      return true;
   }

   virtual bool Shutdown(void)
   {
      m_caption.Shutdown();
      m_value.Shutdown();
      return CNOAT_ComponentBase::Shutdown();
   }

   bool SetRect(const int x,const int y,const int width,const int height)
   {
      if(!CNOAT_ComponentBase::SetRect(x,y,width,height))
         return false;

      const int caption_height=MathMax(16,height*35/100);
      const int value_height=MathMax(0,height-caption_height);

      m_caption.SetRect(x,y,width,caption_height);
      m_value.SetRect(x,y+caption_height,width,value_height);
      return true;
   }

   bool SetValue(const double value)
   {
      if(!m_value.SetValue(value))
         return false;
      return Touch();
   }

   bool SetCaption(const string caption)
   {
      if(!m_caption.SetText(caption))
         return false;
      return Touch();
   }

   bool SetUnit(const string unit)
   {
      if(!m_value.SetUnit(unit))
         return false;
      return Touch();
   }

   bool SetDecimals(const int decimals)
   {
      if(!m_value.SetDecimals(decimals))
         return false;
      return Touch();
   }

   bool SetColorToken(const string token)
   {
      if(!m_value.SetColorToken(token))
         return false;
      return Touch();
   }

   CNOAT_LabelWidget *CaptionWidget(void){ return &m_caption; }
   CNOAT_ValueWidget *ValueWidget(void){ return &m_value; }
};

#endif
