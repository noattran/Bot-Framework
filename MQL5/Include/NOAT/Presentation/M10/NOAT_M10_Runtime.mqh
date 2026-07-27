#ifndef __NOAT_M10_RUNTIME_MQH__
#define __NOAT_M10_RUNTIME_MQH__

#include "NOAT_M10_Types.mqh"
#include "NOAT_M10_StateAdapter.mqh"
#include "NOAT_M10_Renderer.mqh"

class CNOAT_M10_Runtime
  {
private:
   CNOAT_M10_StateAdapter m_adapter;
   CNOAT_M10_Renderer     m_renderer;
   SNOAT_M10_Snapshot     m_snapshot;
   SNOAT_M10_Profile      m_profile;
   ENUM_NOAT_M10_PAGE     m_page;
   ENUM_NOAT_M10_THEME    m_theme;
   bool                   m_initialized;
   bool                   m_force;
   int                    m_stress_iterations;

   void UpdateSkipPercent(void)
     {
      long attempts=m_profile.renders+m_profile.skips;
      m_profile.skip_percent=(attempts>0 ? (double)m_profile.skips*100.0/(double)attempts : 0.0);
     }

public:
   CNOAT_M10_Runtime(void)
     {
      ZeroMemory(m_snapshot);
      ZeroMemory(m_profile);
      m_page=NOAT_M10_PAGE_OVERVIEW;
      m_theme=NOAT_M10_THEME_DARK;
      m_initialized=false;
      m_force=true;
      m_stress_iterations=0;
     }

   bool Initialize(const int x,const int y,const int w,const int h,
                   const int font_size,const int stress_iterations)
     {
      m_renderer.Initialize(0,"NOAT_M10_",x,y,w,h,font_size);
      m_stress_iterations=MathMax(0,stress_iterations);
      m_initialized=true;
      m_force=true;
      Print("NOAT M10: PRESENTATION VERIFICATION HOST ONLINE");
      Print("NOAT M10: keys TAB/F1/F2/F3/F4, T theme, R reset");
      return true;
     }

   void Shutdown(void)
     {
      if(!m_initialized) return;
      m_renderer.Shutdown();
      m_initialized=false;
      Print("NOAT M10: shutdown");
     }

   void Reset(void)
     {
      m_adapter.Reset();
      ZeroMemory(m_profile);
      m_force=true;
      Print("NOAT M10: runtime statistics reset");
     }

   void Update(void)
     {
      if(!m_initialized) return;
      ulong total_start=GetMicrosecondCount();

      ulong snapshot_start=GetMicrosecondCount();
      if(!m_adapter.Capture(m_snapshot))
         return;
      m_profile.snapshot_us=GetMicrosecondCount()-snapshot_start;
      m_profile.ticks++;

      ulong render_start=GetMicrosecondCount();
      m_profile.renders=m_renderer.Renders();
      m_profile.skips=m_renderer.Skips();
      m_profile.object_creates=m_renderer.Creates();
      m_profile.object_updates=m_renderer.Updates();
      m_profile.object_count=m_renderer.ObjectCount();
      UpdateSkipPercent();

      bool rendered=m_renderer.Render(m_snapshot,m_page,m_theme,m_profile,m_force);
      m_profile.render_us=GetMicrosecondCount()-render_start;
      m_force=false;

      // Optional synthetic stress cycle. It exercises the dirty/skip path
      // without creating additional chart objects.
      for(int i=0;i<m_stress_iterations;i++)
         m_renderer.Render(m_snapshot,m_page,m_theme,m_profile,false);

      m_profile.renders=m_renderer.Renders();
      m_profile.skips=m_renderer.Skips();
      m_profile.object_creates=m_renderer.Creates();
      m_profile.object_updates=m_renderer.Updates();
      m_profile.object_count=m_renderer.ObjectCount();
      UpdateSkipPercent();
      m_profile.total_us=GetMicrosecondCount()-total_start;
     }

   void SetPage(const ENUM_NOAT_M10_PAGE page)
     {
      m_page=page;
      m_force=true;
      Print("NOAT M10: page=",EnumToString(page));
     }

   void NextPage(void)
     {
      int p=(int)m_page+1;
      if(p>3) p=0;
      SetPage((ENUM_NOAT_M10_PAGE)p);
     }

   void ToggleTheme(void)
     {
      m_theme=(m_theme==NOAT_M10_THEME_DARK ? NOAT_M10_THEME_LIGHT : NOAT_M10_THEME_DARK);
      m_force=true;
      Print("NOAT M10: theme=",EnumToString(m_theme));
     }

   void HandleChartEvent(const int id,const long &lparam,const double &dparam,const string &sparam)
     {
      if(id!=CHARTEVENT_KEYDOWN) return;
      int key=(int)lparam;

      if(key==9) NextPage();          // TAB
      else if(key==112) SetPage(NOAT_M10_PAGE_OVERVIEW); // F1
      else if(key==113) SetPage(NOAT_M10_PAGE_RISK);     // F2
      else if(key==114) SetPage(NOAT_M10_PAGE_PNL_LOST); // F3
      else if(key==115) SetPage(NOAT_M10_PAGE_DEBUG);    // F4
      else if(key==84 || key==116) ToggleTheme();        // T/t
      else if(key==82 || key==114) Reset();              // R/r
     }
  };

#endif
