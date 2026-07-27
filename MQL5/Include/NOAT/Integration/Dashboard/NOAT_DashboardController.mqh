#ifndef __NOAT_DASHBOARD_CONTROLLER_MQH__
#define __NOAT_DASHBOARD_CONTROLLER_MQH__

#define NOAT_CONTROLLER_MAX_PAGES 16

class CNOAT_DashboardController
{
private:
   bool m_initialized;
   string m_pages[];
   int m_active_index;
   ulong m_revision;
   string m_last_error;

public:
   CNOAT_DashboardController(void)
   {
      m_initialized=false;
      ArrayResize(m_pages,0);
      m_active_index=-1;
      m_revision=0;
      m_last_error="";
   }

   bool Initialize(void)
   {
      if(m_initialized) return false;
      ArrayResize(m_pages,0);
      m_active_index=-1;
      m_revision=1;
      m_last_error="";
      m_initialized=true;
      return true;
   }

   bool Shutdown(void)
   {
      ArrayResize(m_pages,0);
      m_active_index=-1;
      m_revision=0;
      m_last_error="";
      m_initialized=false;
      return true;
   }

   bool AddPage(const string page)
   {
      if(!m_initialized || ArraySize(m_pages)>=NOAT_CONTROLLER_MAX_PAGES)
         return false;

      string normalized=page;
      StringTrimLeft(normalized);
      StringTrimRight(normalized);
      StringToUpper(normalized);

      if(normalized=="") return false;

      for(int i=0;i<ArraySize(m_pages);i++)
         if(m_pages[i]==normalized)
            return false;

      const int count=ArraySize(m_pages);
      if(ArrayResize(m_pages,count+1)!=(count+1))
         return false;

      m_pages[count]=normalized;

      if(m_active_index<0)
         m_active_index=0;

      m_revision++;
      return true;
   }

   bool NextPage(void)
   {
      if(ArraySize(m_pages)==0) return false;
      m_active_index=(m_active_index+1)%ArraySize(m_pages);
      m_revision++;
      return true;
   }

   bool PreviousPage(void)
   {
      if(ArraySize(m_pages)==0) return false;
      m_active_index--;
      if(m_active_index<0)
         m_active_index=ArraySize(m_pages)-1;
      m_revision++;
      return true;
   }

   bool SetPage(const string page)
   {
      string normalized=page;
      StringTrimLeft(normalized);
      StringTrimRight(normalized);
      StringToUpper(normalized);

      for(int i=0;i<ArraySize(m_pages);i++)
      {
         if(m_pages[i]==normalized)
         {
            if(m_active_index==i)
               return true;

            m_active_index=i;
            m_revision++;
            return true;
         }
      }

      m_last_error="Page not found";
      return false;
   }

   bool HandleChartEvent(const int id,
                         const long &lparam,
                         const double &dparam,
                         const string &sparam)
   {
      if(id==CHARTEVENT_KEYDOWN)
      {
         if(lparam==9)  // TAB
            return NextPage();

         if(lparam==112) // F1
            return SetPage("OVERVIEW");

         if(lparam==113) // F2
            return SetPage("RISK");

         if(lparam==114) // F3
            return SetPage("DEBUG");
      }

      return true;
   }

   string ActivePage(void)
   {
      if(m_active_index<0 || m_active_index>=ArraySize(m_pages))
         return "";

      return m_pages[m_active_index];
   }

   int ActiveIndex(void){ return m_active_index; }
   int PageCount(void){ return ArraySize(m_pages); }
   ulong Revision(void){ return m_revision; }
   string LastError(void){ return m_last_error; }
};

#endif
