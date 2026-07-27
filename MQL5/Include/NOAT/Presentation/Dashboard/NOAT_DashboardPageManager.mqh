#ifndef __NOAT_DASHBOARD_PAGE_MANAGER_MQH__
#define __NOAT_DASHBOARD_PAGE_MANAGER_MQH__

#include "NOAT_DashboardTypes.mqh"

class CNOAT_DashboardPageManager
  {
private:
   NOAT_DashboardPage m_pages[NOAT_DASHBOARD_MAX_PAGES];
   int                m_page_count;
   int                m_current_index;

   int FindPageIndex(const string page_id) const
     {
      for(int i=0;i<m_page_count;i++)
         if(m_pages[i].id==page_id) return i;
      return -1;
     }

public:
   CNOAT_DashboardPageManager()
     {
      Reset();
     }

   void Reset()
     {
      m_page_count=0;
      m_current_index=-1;
      for(int i=0;i<NOAT_DASHBOARD_MAX_PAGES;i++) m_pages[i].Reset();
     }

   bool RegisterPage(const string page_id,const string title,string &error)
     {
      error="";
      if(StringLen(page_id)<=0 || StringLen(title)<=0)
        { error="DASHBOARD_PAGE_INVALID"; return false; }
      if(FindPageIndex(page_id)>=0)
        { error="DASHBOARD_PAGE_DUPLICATE:"+page_id; return false; }
      if(m_page_count>=NOAT_DASHBOARD_MAX_PAGES)
        { error="DASHBOARD_PAGE_CAPACITY_REACHED"; return false; }

      NOAT_DashboardPage page;
      page.Reset();
      page.id=page_id;
      page.title=title;
      m_pages[m_page_count]=page;
      if(m_current_index<0) m_current_index=0;
      m_page_count++;
      return true;
     }

   bool SetCurrentPage(const string page_id,string &error)
     {
      error="";
      const int index=FindPageIndex(page_id);
      if(index<0)
        { error="DASHBOARD_PAGE_NOT_FOUND:"+page_id; return false; }
      if(!m_pages[index].enabled)
        { error="DASHBOARD_PAGE_DISABLED:"+page_id; return false; }
      m_current_index=index;
      return true;
     }

   bool NextPage(string &error)
     {
      error="";
      if(m_page_count<=0)
        { error="DASHBOARD_NO_PAGES"; return false; }
      for(int step=1;step<=m_page_count;step++)
        {
         const int index=(m_current_index+step)%m_page_count;
         if(m_pages[index].enabled)
           { m_current_index=index; return true; }
        }
      error="DASHBOARD_NO_ENABLED_PAGE";
      return false;
     }

   bool PreviousPage(string &error)
     {
      error="";
      if(m_page_count<=0)
        { error="DASHBOARD_NO_PAGES"; return false; }
      for(int step=1;step<=m_page_count;step++)
        {
         int index=m_current_index-step;
         while(index<0) index+=m_page_count;
         if(m_pages[index].enabled)
           { m_current_index=index; return true; }
        }
      error="DASHBOARD_NO_ENABLED_PAGE";
      return false;
     }

   bool SetPageEnabled(const string page_id,const bool enabled,string &error)
     {
      error="";
      const int index=FindPageIndex(page_id);
      if(index<0)
        { error="DASHBOARD_PAGE_NOT_FOUND:"+page_id; return false; }
      m_pages[index].enabled=enabled;
      if(index==m_current_index && !enabled) return NextPage(error);
      return true;
     }

   bool UpsertRow(const string page_id,
                  const string row_key,
                  const string label,
                  const string value,
                  const color value_color,
                  string &error)
     {
      error="";
      const int page_index=FindPageIndex(page_id);
      if(page_index<0)
        { error="DASHBOARD_PAGE_NOT_FOUND:"+page_id; return false; }
      if(StringLen(row_key)<=0)
        { error="DASHBOARD_ROW_KEY_EMPTY"; return false; }

      int row_index=-1;
      for(int i=0;i<m_pages[page_index].row_count;i++)
         if(m_pages[page_index].rows[i].key==row_key)
           { row_index=i; break; }

      if(row_index<0)
        {
         if(m_pages[page_index].row_count>=NOAT_DASHBOARD_MAX_ROWS)
           { error="DASHBOARD_ROW_CAPACITY_REACHED:"+page_id; return false; }
         row_index=m_pages[page_index].row_count;
         m_pages[page_index].row_count++;
         m_pages[page_index].rows[row_index].Reset();
         m_pages[page_index].rows[row_index].key=row_key;
        }

      m_pages[page_index].rows[row_index].label=label;
      m_pages[page_index].rows[row_index].value=value;
      m_pages[page_index].rows[row_index].value_color=value_color;
      m_pages[page_index].rows[row_index].visible=true;
      return true;
     }

   bool HideRow(const string page_id,const string row_key,string &error)
     {
      error="";
      const int page_index=FindPageIndex(page_id);
      if(page_index<0)
        { error="DASHBOARD_PAGE_NOT_FOUND:"+page_id; return false; }
      for(int i=0;i<m_pages[page_index].row_count;i++)
        {
         if(m_pages[page_index].rows[i].key==row_key)
           {
            m_pages[page_index].rows[i].visible=false;
            return true;
           }
        }
      error="DASHBOARD_ROW_NOT_FOUND:"+row_key;
      return false;
     }

   int PageCount() const { return m_page_count; }
   int CurrentIndex() const { return m_current_index; }

   string CurrentPageId() const
     {
      if(m_current_index<0 || m_current_index>=m_page_count) return "";
      return m_pages[m_current_index].id;
     }

   NOAT_DashboardPage CurrentPage() const
     {
      NOAT_DashboardPage empty;
      empty.Reset();
      if(m_current_index<0 || m_current_index>=m_page_count) return empty;
      return m_pages[m_current_index];
     }

   NOAT_DashboardPage PageAt(const int index) const
     {
      NOAT_DashboardPage empty;
      empty.Reset();
      if(index<0 || index>=m_page_count) return empty;
      return m_pages[index];
     }
  };

#endif
