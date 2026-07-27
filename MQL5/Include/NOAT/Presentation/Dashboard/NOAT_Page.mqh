#ifndef __NOAT_PAGE_MQH__
#define __NOAT_PAGE_MQH__

//+------------------------------------------------------------------+
//| NOAT Framework                                                   |
//| M08-002-002 - Page Object RC1                                    |
//| Responsibility: page lifecycle, state and section-name registry. |
//| Does NOT know Dashboard, Renderer, Theme or Chart Objects.        |
//+------------------------------------------------------------------+

#define NOAT_PAGE_MAX_SECTIONS 32

enum ENUM_NOAT_PAGE_CHANGE_REASON
{
   NOAT_PAGE_CHANGE_NONE=0,
   NOAT_PAGE_CHANGE_INITIALIZED,
   NOAT_PAGE_CHANGE_ACTIVATED,
   NOAT_PAGE_CHANGE_DEACTIVATED,
   NOAT_PAGE_CHANGE_ENABLED,
   NOAT_PAGE_CHANGE_DISABLED,
   NOAT_PAGE_CHANGE_SECTION_ADDED,
   NOAT_PAGE_CHANGE_SECTION_REMOVED,
   NOAT_PAGE_CHANGE_MANUAL_DIRTY,
   NOAT_PAGE_CHANGE_RENDERED,
   NOAT_PAGE_CHANGE_SHUTDOWN
};

struct SNOAT_PageSectionEntry
{
   string name;
   bool   enabled;
};

class CNOAT_Page
{
private:
   string                       m_name;
   SNOAT_PageSectionEntry       m_sections[];
   bool                         m_initialized;
   bool                         m_active;
   bool                         m_enabled;
   bool                         m_dirty;
   ulong                        m_revision;
   ENUM_NOAT_PAGE_CHANGE_REASON m_last_change_reason;
   string                       m_last_error;

   string NormalizeName(const string value)
   {
      string result=value;
      StringTrimLeft(result);
      StringTrimRight(result);
      StringToUpper(result);
      return result;
   }

   int FindSectionIndex(const string normalized_name)
   {
      const int count=ArraySize(m_sections);
      for(int i=0;i<count;i++)
      {
         if(m_sections[i].name==normalized_name)
            return i;
      }
      return -1;
   }

   void SetError(const string message)
   {
      m_last_error=message;
   }

   void Touch(const ENUM_NOAT_PAGE_CHANGE_REASON reason)
   {
      m_dirty=true;
      m_revision++;
      m_last_change_reason=reason;
      m_last_error="";
   }

public:
   CNOAT_Page(void)
   {
      m_name="";
      ArrayResize(m_sections,0);
      m_initialized=false;
      m_active=false;
      m_enabled=true;
      m_dirty=false;
      m_revision=0;
      m_last_change_reason=NOAT_PAGE_CHANGE_NONE;
      m_last_error="";
   }

   ~CNOAT_Page(void)
   {
      Shutdown();
   }

   bool Initialize(const string page_name)
   {
      if(m_initialized)
      {
         SetError("Page is already initialized");
         return false;
      }

      const string normalized=NormalizeName(page_name);
      if(normalized=="")
      {
         SetError("Page name is empty");
         return false;
      }

      m_name=normalized;
      ArrayResize(m_sections,0);
      m_initialized=true;
      m_active=false;
      m_enabled=true;
      m_dirty=true;
      m_revision=1;
      m_last_change_reason=NOAT_PAGE_CHANGE_INITIALIZED;
      m_last_error="";
      return true;
   }

   bool Shutdown(void)
   {
      if(!m_initialized)
         return true;

      ArrayResize(m_sections,0);
      m_name="";
      m_active=false;
      m_enabled=true;
      m_dirty=false;
      m_revision=0;
      m_last_change_reason=NOAT_PAGE_CHANGE_SHUTDOWN;
      m_last_error="";
      m_initialized=false;
      return true;
   }

   bool Activate(void)
   {
      if(!m_initialized)
      {
         SetError("Page is not initialized");
         return false;
      }

      if(!m_enabled)
      {
         SetError("Disabled page cannot be activated: "+m_name);
         return false;
      }

      if(m_active)
      {
         m_last_error="";
         return true;
      }

      m_active=true;
      Touch(NOAT_PAGE_CHANGE_ACTIVATED);
      return true;
   }

   bool Deactivate(void)
   {
      if(!m_initialized)
      {
         SetError("Page is not initialized");
         return false;
      }

      if(!m_active)
      {
         m_last_error="";
         return true;
      }

      m_active=false;
      Touch(NOAT_PAGE_CHANGE_DEACTIVATED);
      return true;
   }

   bool SetEnabled(const bool enabled)
   {
      if(!m_initialized)
      {
         SetError("Page is not initialized");
         return false;
      }

      if(m_enabled==enabled)
      {
         m_last_error="";
         return true;
      }

      if(!enabled && m_active)
      {
         SetError("Cannot disable active page: "+m_name);
         return false;
      }

      m_enabled=enabled;
      Touch(enabled ? NOAT_PAGE_CHANGE_ENABLED : NOAT_PAGE_CHANGE_DISABLED);
      return true;
   }

   bool AddSection(const string section_name)
   {
      if(!m_initialized)
      {
         SetError("Page is not initialized");
         return false;
      }

      const string normalized=NormalizeName(section_name);
      if(normalized=="")
      {
         SetError("Section name is empty");
         return false;
      }

      if(FindSectionIndex(normalized)>=0)
      {
         SetError("Duplicate section: "+normalized);
         return false;
      }

      const int count=ArraySize(m_sections);
      if(count>=NOAT_PAGE_MAX_SECTIONS)
      {
         SetError("Section limit reached");
         return false;
      }

      if(ArrayResize(m_sections,count+1)!=(count+1))
      {
         SetError("Cannot allocate section registry");
         return false;
      }

      m_sections[count].name=normalized;
      m_sections[count].enabled=true;
      Touch(NOAT_PAGE_CHANGE_SECTION_ADDED);
      return true;
   }

   bool RemoveSection(const string section_name)
   {
      if(!m_initialized)
      {
         SetError("Page is not initialized");
         return false;
      }

      const string normalized=NormalizeName(section_name);
      const int index=FindSectionIndex(normalized);
      if(index<0)
      {
         SetError("Section not found: "+normalized);
         return false;
      }

      const int count=ArraySize(m_sections);
      for(int i=index;i<count-1;i++)
         m_sections[i]=m_sections[i+1];

      if(ArrayResize(m_sections,count-1)!=(count-1))
      {
         SetError("Cannot resize section registry");
         return false;
      }

      Touch(NOAT_PAGE_CHANGE_SECTION_REMOVED);
      return true;
   }

   bool SetSectionEnabled(const string section_name,const bool enabled)
   {
      if(!m_initialized)
      {
         SetError("Page is not initialized");
         return false;
      }

      const string normalized=NormalizeName(section_name);
      const int index=FindSectionIndex(normalized);
      if(index<0)
      {
         SetError("Section not found: "+normalized);
         return false;
      }

      if(m_sections[index].enabled==enabled)
      {
         m_last_error="";
         return true;
      }

      m_sections[index].enabled=enabled;
      Touch(NOAT_PAGE_CHANGE_MANUAL_DIRTY);
      return true;
   }

   bool MarkDirty(void)
   {
      if(!m_initialized)
      {
         SetError("Page is not initialized");
         return false;
      }

      Touch(NOAT_PAGE_CHANGE_MANUAL_DIRTY);
      return true;
   }

   // Page-level integration hook. RC1 intentionally performs no drawing.
   bool Render(void)
   {
      if(!m_initialized)
      {
         SetError("Page is not initialized");
         return false;
      }

      m_dirty=false;
      m_last_change_reason=NOAT_PAGE_CHANGE_RENDERED;
      m_last_error="";
      return true;
   }

   bool Update(void)
   {
      if(!m_initialized)
      {
         SetError("Page is not initialized");
         return false;
      }

      if(m_dirty)
         return Render();

      m_last_error="";
      return true;
   }

   bool IsInitialized(void) { return m_initialized; }
   bool IsActive(void)      { return m_active; }
   bool IsEnabled(void)     { return m_enabled; }
   bool IsDirty(void)       { return m_dirty; }
   int  SectionCount(void)  { return ArraySize(m_sections); }
   ulong Revision(void)     { return m_revision; }

   string Name(void)
   {
      return m_name;
   }

   string SectionName(const int index)
   {
      if(index<0 || index>=ArraySize(m_sections))
         return "";
      return m_sections[index].name;
   }

   bool HasSection(const string section_name)
   {
      return FindSectionIndex(NormalizeName(section_name))>=0;
   }

   bool IsSectionEnabled(const string section_name)
   {
      const int index=FindSectionIndex(NormalizeName(section_name));
      if(index<0)
         return false;
      return m_sections[index].enabled;
   }

   ENUM_NOAT_PAGE_CHANGE_REASON LastChangeReason(void)
   {
      return m_last_change_reason;
   }

   string LastChangeReasonText(void)
   {
      switch(m_last_change_reason)
      {
         case NOAT_PAGE_CHANGE_INITIALIZED:     return "INITIALIZED";
         case NOAT_PAGE_CHANGE_ACTIVATED:       return "ACTIVATED";
         case NOAT_PAGE_CHANGE_DEACTIVATED:     return "DEACTIVATED";
         case NOAT_PAGE_CHANGE_ENABLED:         return "ENABLED";
         case NOAT_PAGE_CHANGE_DISABLED:        return "DISABLED";
         case NOAT_PAGE_CHANGE_SECTION_ADDED:   return "SECTION_ADDED";
         case NOAT_PAGE_CHANGE_SECTION_REMOVED: return "SECTION_REMOVED";
         case NOAT_PAGE_CHANGE_MANUAL_DIRTY:    return "MANUAL_DIRTY";
         case NOAT_PAGE_CHANGE_RENDERED:        return "RENDERED";
         case NOAT_PAGE_CHANGE_SHUTDOWN:        return "SHUTDOWN";
         default:                               return "NONE";
      }
   }

   string LastError(void)
   {
      return m_last_error;
   }
};

#endif // __NOAT_PAGE_MQH__
