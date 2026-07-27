#ifndef __NOAT_DASHBOARD_BUILDER_MQH__
#define __NOAT_DASHBOARD_BUILDER_MQH__

#define NOAT_DSL_MAX_PAGES       8
#define NOAT_DSL_MAX_SECTIONS   32
#define NOAT_DSL_MAX_COMPONENTS 256
#define NOAT_DSL_UID_NONE       -1

enum ENUM_NOAT_DSL_COMPONENT_KIND
{
   NOAT_DSL_COMPONENT_UNKNOWN=0,
   NOAT_DSL_COMPONENT_TITLE_CARD,
   NOAT_DSL_COMPONENT_METRIC_CARD,
   NOAT_DSL_COMPONENT_STATUS_CARD,
   NOAT_DSL_COMPONENT_PROGRESS_CARD,
   NOAT_DSL_COMPONENT_SECTION_HEADER,
   NOAT_DSL_COMPONENT_STATISTIC_ROW,
   NOAT_DSL_COMPONENT_DEBUG_ITEM,
   NOAT_DSL_COMPONENT_DECISION_ITEM,
   NOAT_DSL_COMPONENT_INFO_BANNER,
   NOAT_DSL_COMPONENT_WARNING_BANNER
};

struct SNOAT_DSLPage
{
   int uid;
   string name;
   bool visible;
};

struct SNOAT_DSLSection
{
   int uid;
   int page_uid;
   string name;
   bool visible;
};

struct SNOAT_DSLComponent
{
   int uid;
   int page_uid;
   int section_uid;
   string id;
   ENUM_NOAT_DSL_COMPONENT_KIND kind;
   string title;
   string subtitle;
   string unit;
   double value;
   double minimum;
   double maximum;
   int status;
   string message;
   bool visible;
};

class CNOAT_DashboardBuilder
{
private:
   bool m_initialized;
   string m_dashboard_id;

   SNOAT_DSLPage m_pages[];
   SNOAT_DSLSection m_sections[];
   SNOAT_DSLComponent m_components[];

   int m_active_page_uid;
   int m_active_section_uid;
   int m_next_uid;
   ulong m_revision;
   string m_last_error;

   string Normalize(const string value)
   {
      string result=value;
      StringTrimLeft(result);
      StringTrimRight(result);
      return result;
   }

   int FindPageIndex(const int uid)
   {
      for(int i=0;i<ArraySize(m_pages);i++)
         if(m_pages[i].uid==uid)
            return i;
      return -1;
   }

   int FindSectionIndex(const int uid)
   {
      for(int i=0;i<ArraySize(m_sections);i++)
         if(m_sections[i].uid==uid)
            return i;
      return -1;
   }

   int FindComponentIndex(const int uid)
   {
      for(int i=0;i<ArraySize(m_components);i++)
         if(m_components[i].uid==uid)
            return i;
      return -1;
   }

   int AllocateUid(void)
   {
      const int uid=m_next_uid;
      m_next_uid++;
      return uid;
   }

   bool AddComponentInternal(const ENUM_NOAT_DSL_COMPONENT_KIND kind,
                             const string id,
                             const string title,
                             const string subtitle,
                             const double value,
                             const string unit,
                             const double minimum,
                             const double maximum,
                             const int status,
                             const string message)
   {
      if(!m_initialized)
      {
         m_last_error="DashboardBuilder is not initialized";
         return false;
      }

      if(m_active_page_uid==NOAT_DSL_UID_NONE ||
         m_active_section_uid==NOAT_DSL_UID_NONE)
      {
         m_last_error="Active page/section is not selected";
         return false;
      }

      if(ArraySize(m_components)>=NOAT_DSL_MAX_COMPONENTS)
      {
         m_last_error="Component limit reached";
         return false;
      }

      const string normalized_id=Normalize(id);
      if(normalized_id=="")
      {
         m_last_error="Component id is empty";
         return false;
      }

      const int count=ArraySize(m_components);
      if(ArrayResize(m_components,count+1)!=(count+1))
      {
         m_last_error="Cannot allocate component";
         return false;
      }

      m_components[count].uid=AllocateUid();
      m_components[count].page_uid=m_active_page_uid;
      m_components[count].section_uid=m_active_section_uid;
      m_components[count].id=normalized_id;
      m_components[count].kind=kind;
      m_components[count].title=title;
      m_components[count].subtitle=subtitle;
      m_components[count].unit=unit;
      m_components[count].value=value;
      m_components[count].minimum=minimum;
      m_components[count].maximum=maximum;
      m_components[count].status=status;
      m_components[count].message=message;
      m_components[count].visible=true;

      m_revision++;
      m_last_error="";
      return true;
   }

public:
   CNOAT_DashboardBuilder(void)
   {
      m_initialized=false;
      m_dashboard_id="";
      ArrayResize(m_pages,0);
      ArrayResize(m_sections,0);
      ArrayResize(m_components,0);
      m_active_page_uid=NOAT_DSL_UID_NONE;
      m_active_section_uid=NOAT_DSL_UID_NONE;
      m_next_uid=1;
      m_revision=0;
      m_last_error="";
   }

   bool Initialize(const string dashboard_id)
   {
      if(m_initialized)
      {
         m_last_error="DashboardBuilder is already initialized";
         return false;
      }

      const string normalized=Normalize(dashboard_id);
      if(normalized=="")
      {
         m_last_error="Dashboard id is empty";
         return false;
      }

      m_dashboard_id=normalized;
      ArrayResize(m_pages,0);
      ArrayResize(m_sections,0);
      ArrayResize(m_components,0);
      m_active_page_uid=NOAT_DSL_UID_NONE;
      m_active_section_uid=NOAT_DSL_UID_NONE;
      m_next_uid=1;
      m_revision=1;
      m_last_error="";
      m_initialized=true;
      return true;
   }

   bool Shutdown(void)
   {
      ArrayResize(m_pages,0);
      ArrayResize(m_sections,0);
      ArrayResize(m_components,0);
      m_initialized=false;
      m_dashboard_id="";
      m_active_page_uid=NOAT_DSL_UID_NONE;
      m_active_section_uid=NOAT_DSL_UID_NONE;
      m_next_uid=1;
      m_revision=0;
      m_last_error="";
      return true;
   }

   bool Page(const string name)
   {
      if(!m_initialized)
      {
         m_last_error="DashboardBuilder is not initialized";
         return false;
      }

      if(ArraySize(m_pages)>=NOAT_DSL_MAX_PAGES)
      {
         m_last_error="Page limit reached";
         return false;
      }

      const string normalized=Normalize(name);
      if(normalized=="")
      {
         m_last_error="Page name is empty";
         return false;
      }

      const int count=ArraySize(m_pages);
      if(ArrayResize(m_pages,count+1)!=(count+1))
      {
         m_last_error="Cannot allocate page";
         return false;
      }

      m_pages[count].uid=AllocateUid();
      m_pages[count].name=normalized;
      m_pages[count].visible=true;

      m_active_page_uid=m_pages[count].uid;
      m_active_section_uid=NOAT_DSL_UID_NONE;
      m_revision++;
      m_last_error="";
      return true;
   }

   bool Section(const string name)
   {
      if(!m_initialized || m_active_page_uid==NOAT_DSL_UID_NONE)
      {
         m_last_error="Active page is not selected";
         return false;
      }

      if(ArraySize(m_sections)>=NOAT_DSL_MAX_SECTIONS)
      {
         m_last_error="Section limit reached";
         return false;
      }

      const string normalized=Normalize(name);
      if(normalized=="")
      {
         m_last_error="Section name is empty";
         return false;
      }

      const int count=ArraySize(m_sections);
      if(ArrayResize(m_sections,count+1)!=(count+1))
      {
         m_last_error="Cannot allocate section";
         return false;
      }

      m_sections[count].uid=AllocateUid();
      m_sections[count].page_uid=m_active_page_uid;
      m_sections[count].name=normalized;
      m_sections[count].visible=true;

      m_active_section_uid=m_sections[count].uid;
      m_revision++;
      m_last_error="";
      return true;
   }

   bool TitleCard(const string id,const string title,const string subtitle="")
   {
      return AddComponentInternal(NOAT_DSL_COMPONENT_TITLE_CARD,id,title,subtitle,0.0,"",0.0,0.0,0,"");
   }

   bool MetricCard(const string id,const string title,const double value,const string unit="")
   {
      return AddComponentInternal(NOAT_DSL_COMPONENT_METRIC_CARD,id,title,"",value,unit,0.0,0.0,0,"");
   }

   bool StatusCard(const string id,const string title,const int status,const string message="")
   {
      return AddComponentInternal(NOAT_DSL_COMPONENT_STATUS_CARD,id,title,"",0.0,"",0.0,0.0,status,message);
   }

   bool ProgressCard(const string id,const string title,const double minimum,const double maximum,const double value)
   {
      return AddComponentInternal(NOAT_DSL_COMPONENT_PROGRESS_CARD,id,title,"",value,"",minimum,maximum,0,"");
   }

   bool StatisticRow(const string id,const string title,const double value,const string unit="")
   {
      return AddComponentInternal(NOAT_DSL_COMPONENT_STATISTIC_ROW,id,title,"",value,unit,0.0,0.0,0,"");
   }

   bool InfoBanner(const string id,const string message)
   {
      return AddComponentInternal(NOAT_DSL_COMPONENT_INFO_BANNER,id,"","",0.0,"",0.0,0.0,0,message);
   }

   bool WarningBanner(const string id,const string message)
   {
      return AddComponentInternal(NOAT_DSL_COMPONENT_WARNING_BANNER,id,"","",0.0,"",0.0,0.0,0,message);
   }

   bool SetComponentValue(const string id,const double value)
   {
      for(int i=0;i<ArraySize(m_components);i++)
      {
         if(m_components[i].id==id)
         {
            if(m_components[i].value==value)
               return true;

            m_components[i].value=value;
            m_revision++;
            return true;
         }
      }

      m_last_error="Component id not found";
      return false;
   }

   bool SetComponentStatus(const string id,const int status,const string message)
   {
      for(int i=0;i<ArraySize(m_components);i++)
      {
         if(m_components[i].id==id)
         {
            m_components[i].status=status;
            m_components[i].message=message;
            m_revision++;
            return true;
         }
      }

      m_last_error="Component id not found";
      return false;
   }

   bool GetPageAt(const int index,SNOAT_DSLPage &page)
   {
      if(index<0 || index>=ArraySize(m_pages))
         return false;

      page=m_pages[index];
      return true;
   }

   bool GetSectionAt(const int index,SNOAT_DSLSection &section)
   {
      if(index<0 || index>=ArraySize(m_sections))
         return false;

      section=m_sections[index];
      return true;
   }

   bool GetComponentAt(const int index,SNOAT_DSLComponent &component)
   {
      if(index<0 || index>=ArraySize(m_components))
         return false;

      component=m_components[index];
      return true;
   }

   bool IsInitialized(void){ return m_initialized; }
   string DashboardId(void){ return m_dashboard_id; }
   int PageCount(void){ return ArraySize(m_pages); }
   int SectionCount(void){ return ArraySize(m_sections); }
   int ComponentCount(void){ return ArraySize(m_components); }
   int ActivePageUid(void){ return m_active_page_uid; }
   int ActiveSectionUid(void){ return m_active_section_uid; }
   ulong Revision(void){ return m_revision; }
   string LastError(void){ return m_last_error; }
};

#endif
