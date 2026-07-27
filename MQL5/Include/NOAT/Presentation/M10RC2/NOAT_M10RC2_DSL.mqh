#ifndef __NOAT_M10RC2_DSL_MQH__
#define __NOAT_M10RC2_DSL_MQH__

#include "NOAT_M10RC2_Types.mqh"

class CNOAT_M10RC2_DashboardBuilder
  {
private:
   SNOAT_M10RC2_Component m_items[NOAT_M10RC2_MAX_COMPONENTS];
   int m_count;
   long m_revision;

   bool Add(const ENUM_NOAT_M10RC2_COMPONENT type,
            const string id,
            const string caption,
            const string value,
            const string detail,
            const double progress,
            const ENUM_NOAT_M10RC2_TONE tone)
     {
      if(m_count>=NOAT_M10RC2_MAX_COMPONENTS) return false;
      m_items[m_count].id=id;
      m_items[m_count].type=type;
      m_items[m_count].caption=caption;
      m_items[m_count].value=value;
      m_items[m_count].detail=detail;
      m_items[m_count].progress=progress;
      m_items[m_count].tone=tone;
      m_items[m_count].visible=true;
      m_items[m_count].x=0; m_items[m_count].y=0;
      m_items[m_count].w=0; m_items[m_count].h=0;
      m_count++;
      m_revision++;
      return true;
     }

public:
   CNOAT_M10RC2_DashboardBuilder(void) { m_count=0; m_revision=0; }

   CNOAT_M10RC2_DashboardBuilder *Begin(void)
     {
      m_count=0;
      m_revision++;
      return &this;
     }

   CNOAT_M10RC2_DashboardBuilder *Title(const string id,const string title,const string detail="")
     {
      Add(NOAT_M10RC2_COMPONENT_TITLE,id,title,"",detail,0.0,NOAT_M10RC2_TONE_ACCENT);
      return &this;
     }

   CNOAT_M10RC2_DashboardBuilder *Metric(const string id,const string caption,
                                        const string value,
                                        const ENUM_NOAT_M10RC2_TONE tone=NOAT_M10RC2_TONE_NORMAL,
                                        const string detail="")
     {
      Add(NOAT_M10RC2_COMPONENT_METRIC,id,caption,value,detail,0.0,tone);
      return &this;
     }

   CNOAT_M10RC2_DashboardBuilder *Status(const string id,const string caption,
                                        const string value,const string detail,
                                        const ENUM_NOAT_M10RC2_TONE tone)
     {
      Add(NOAT_M10RC2_COMPONENT_STATUS,id,caption,value,detail,0.0,tone);
      return &this;
     }

   CNOAT_M10RC2_DashboardBuilder *Progress(const string id,const string caption,
                                          const string value,const double progress,
                                          const ENUM_NOAT_M10RC2_TONE tone,
                                          const string detail="")
     {
      Add(NOAT_M10RC2_COMPONENT_PROGRESS,id,caption,value,detail,progress,tone);
      return &this;
     }

   CNOAT_M10RC2_DashboardBuilder *Text(const string id,const string caption,
                                      const string value,
                                      const ENUM_NOAT_M10RC2_TONE tone=NOAT_M10RC2_TONE_NORMAL)
     {
      Add(NOAT_M10RC2_COMPONENT_TEXT,id,caption,value,"",0.0,tone);
      return &this;
     }

   int Count(void) const { return m_count; }
   long Revision(void) const { return m_revision; }

   bool Get(const int index,SNOAT_M10RC2_Component &out) const
     {
      if(index<0 || index>=m_count) return false;
      out=m_items[index];
      return true;
     }
  };

#endif
