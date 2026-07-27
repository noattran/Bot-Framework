#ifndef __NOAT_BANNER_MQH__
#define __NOAT_BANNER_MQH__

#include "NOAT_ComponentBase.mqh"
#include "../Widgets/NOAT_LabelWidget.mqh"
#include "../Widgets/NOAT_StatusWidget.mqh"

class CNOAT_Banner : public CNOAT_ComponentBase
{
private:
   CNOAT_StatusWidget m_banner;

public:
   bool InitializeInfo(const string id,
                       const string message)
   {
      if(!CNOAT_ComponentBase::Initialize(id,NOAT_COMPONENT_INFO_BANNER))
         return false;

      if(!m_banner.Initialize(id+"_INFO",message))
         return false;

      m_banner.SetStatus(NOAT_STATUS_PASS);
      return true;
   }

   bool InitializeWarning(const string id,
                          const string message)
   {
      if(!CNOAT_ComponentBase::Initialize(id,NOAT_COMPONENT_WARNING_BANNER))
         return false;

      if(!m_banner.Initialize(id+"_WARNING",message))
         return false;

      m_banner.SetStatus(NOAT_STATUS_WARNING);
      return true;
   }

   virtual bool Shutdown(void)
   {
      m_banner.Shutdown();
      return CNOAT_ComponentBase::Shutdown();
   }

   bool SetRect(const int x,const int y,const int width,const int height)
   {
      if(!CNOAT_ComponentBase::SetRect(x,y,width,height))
         return false;

      m_banner.SetRect(x,y,width,height);
      return true;
   }

   CNOAT_StatusWidget *StatusWidget(void){ return &m_banner; }
};

#endif
