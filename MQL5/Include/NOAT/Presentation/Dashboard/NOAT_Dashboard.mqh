#ifndef __NOAT_DASHBOARD_MQH__
#define __NOAT_DASHBOARD_MQH__

//+------------------------------------------------------------------+
//| NOAT Framework                                                   |
//| M08-002-001 - Dashboard Root Object RC1                          |
//| Responsibility: lifecycle + page registry + active page state    |
//| Does NOT render chart objects and does NOT know widgets/layout.   |
//+------------------------------------------------------------------+

#define NOAT_DASHBOARD_MAX_PAGES 16

struct SNOAT_DashboardPageEntry
{
   string name;
   bool   enabled;
};

class CNOAT_Dashboard
{
private:
   SNOAT_DashboardPageEntry m_pages[];
   string                   m_active_page;
   bool                     m_initialized;
   bool                     m_dirty;
   ulong                    m_revision;
   string                   m_last_error;

   string NormalizePageName(const string page_name)
   {
      string result=page_name;
      StringTrimLeft(result);
      StringTrimRight(result);
      StringToUpper(result);
      return result;
   }

   int FindPageIndex(const string normalized_name)
   {
      const int count=ArraySize(m_pages);
      for(int i=0;i<count;i++)
      {
         if(m_pages[i].name==normalized_name)
            return i;
      }
      return -1;
   }

   void SetError(const string message)
   {
      m_last_error=message;
   }

public:
   CNOAT_Dashboard(void)
   {
      ArrayResize(m_pages,0);
      m_active_page="";
      m_initialized=false;
      m_dirty=false;
      m_revision=0;
      m_last_error="";
   }

   ~CNOAT_Dashboard(void)
   {
      Shutdown();
   }

   bool Initialize(void)
   {
      if(m_initialized)
         return true;

      ArrayResize(m_pages,0);
      m_active_page="";
      m_dirty=true;
      m_revision=1;
      m_last_error="";
      m_initialized=true;
      return true;
   }

   bool Shutdown(void)
   {
      if(!m_initialized)
         return true;

      ArrayResize(m_pages,0);
      m_active_page="";
      m_dirty=false;
      m_revision=0;
      m_last_error="";
      m_initialized=false;
      return true;
   }

   bool AddPage(const string page_name)
   {
      if(!m_initialized)
      {
         SetError("Dashboard is not initialized");
         return false;
      }

      const string normalized=NormalizePageName(page_name);
      if(normalized=="")
      {
         SetError("Page name is empty");
         return false;
      }

      if(FindPageIndex(normalized)>=0)
      {
         SetError("Duplicate page: "+normalized);
         return false;
      }

      const int count=ArraySize(m_pages);
      if(count>=NOAT_DASHBOARD_MAX_PAGES)
      {
         SetError("Page limit reached");
         return false;
      }

      if(ArrayResize(m_pages,count+1)!=(count+1))
      {
         SetError("Cannot allocate page registry");
         return false;
      }

      m_pages[count].name=normalized;
      m_pages[count].enabled=true;

      if(m_active_page=="")
         m_active_page=normalized;

      m_dirty=true;
      m_revision++;
      m_last_error="";
      return true;
   }

   bool SetActivePage(const string page_name)
   {
      if(!m_initialized)
      {
         SetError("Dashboard is not initialized");
         return false;
      }

      const string normalized=NormalizePageName(page_name);
      const int index=FindPageIndex(normalized);
      if(index<0)
      {
         SetError("Page not found: "+normalized);
         return false;
      }

      if(!m_pages[index].enabled)
      {
         SetError("Page is disabled: "+normalized);
         return false;
      }

      if(m_active_page==normalized)
      {
         m_last_error="";
         return true;
      }

      m_active_page=normalized;
      m_dirty=true;
      m_revision++;
      m_last_error="";
      return true;
   }

   bool SetPageEnabled(const string page_name,const bool enabled)
   {
      if(!m_initialized)
      {
         SetError("Dashboard is not initialized");
         return false;
      }

      const string normalized=NormalizePageName(page_name);
      const int index=FindPageIndex(normalized);
      if(index<0)
      {
         SetError("Page not found: "+normalized);
         return false;
      }

      if(m_pages[index].enabled==enabled)
         return true;

      if(!enabled && m_active_page==normalized)
      {
         SetError("Cannot disable active page");
         return false;
      }

      m_pages[index].enabled=enabled;
      m_dirty=true;
      m_revision++;
      m_last_error="";
      return true;
   }

   // Root-level render/update hooks. RC1 intentionally performs no drawing.
   bool Render(void)
   {
      if(!m_initialized)
      {
         SetError("Dashboard is not initialized");
         return false;
      }

      // Future renderer integration point.
      m_dirty=false;
      m_last_error="";
      return true;
   }

   bool Update(void)
   {
      if(!m_initialized)
      {
         SetError("Dashboard is not initialized");
         return false;
      }

      if(m_dirty)
         return Render();

      m_last_error="";
      return true;
   }

   bool IsInitialized(void) { return m_initialized; }
   bool IsDirty(void)       { return m_dirty; }
   int  PageCount(void)     { return ArraySize(m_pages); }
   ulong Revision(void)     { return m_revision; }

   string ActivePage(void)
   {
      return m_active_page;
   }

   string PageName(const int index)
   {
      if(index<0 || index>=ArraySize(m_pages))
         return "";
      return m_pages[index].name;
   }

   bool IsPageEnabled(const string page_name)
   {
      const int index=FindPageIndex(NormalizePageName(page_name));
      if(index<0)
         return false;
      return m_pages[index].enabled;
   }

   string LastError(void)
   {
      return m_last_error;
   }
};

#endif // __NOAT_DASHBOARD_MQH__
