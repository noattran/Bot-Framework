#ifndef __NOAT_M10RC2_RUNTIME_MQH__
#define __NOAT_M10RC2_RUNTIME_MQH__

#include "NOAT_M10RC2_Types.mqh"
#include "NOAT_M10RC2_StateAdapter.mqh"
#include "NOAT_M10RC2_DSL.mqh"
#include "NOAT_M10RC2_AutoLayout.mqh"
#include "NOAT_M10RC2_RenderModel.mqh"
#include "NOAT_M10RC2_Composer.mqh"
#include "NOAT_M10RC2_Renderer.mqh"

class CNOAT_M10RC2_Runtime
  {
private:
   CNOAT_M10RC2_StateAdapter m_adapter;
   CNOAT_M10RC2_DashboardBuilder m_builder;
   CNOAT_M10RC2_AutoLayout m_layout;
   CNOAT_M10RC2_RenderModel m_model;
   CNOAT_M10RC2_Composer m_composer;
   CNOAT_M10RC2_Renderer m_renderer;

   SNOAT_M10RC2_Snapshot m_snapshot;
   SNOAT_M10RC2_Profile m_profile;
   SNOAT_M10RC2_RenderNode m_nodes[NOAT_M10RC2_MAX_NODES];

   ENUM_NOAT_M10RC2_PAGE m_page;
   ENUM_NOAT_M10RC2_THEME m_theme;
   bool m_initialized;
   bool m_force;
   int m_x,m_y,m_w,m_h;
   int m_stress_iterations;
   ulong m_last_frame_us;
   ulong m_render_sum_us;

   void UpdateStats(void)
     {
      m_profile.build_revision=m_builder.Revision();
      m_profile.layout_revision=m_layout.Revision();
      m_profile.render_revision=m_model.Revision();
      m_profile.renders=m_renderer.Renders();
      m_profile.skips=m_renderer.Skips();

      long attempts=m_profile.renders+m_profile.skips;
      m_profile.skip_percent=(attempts>0 ? (double)m_profile.skips*100.0/(double)attempts : 0.0);

      m_profile.object_creates=m_renderer.Creates();
      m_profile.object_updates=m_renderer.Updates();
      m_renderer.ObjectStats(m_profile.object_total,
                             m_profile.object_visible,
                             m_profile.object_hidden,
                             m_profile.object_labels,
                             m_profile.object_panels);
     }

   string Footer(void) const
     {
      return "TAB next | F1 Overview | F2 Risk | F3 PNL-Lost | F4 Debug | T Theme | R Reset";
     }

public:
   CNOAT_M10RC2_Runtime(void)
     {
      ZeroMemory(m_snapshot);
      ZeroMemory(m_profile);
      m_page=NOAT_M10RC2_PAGE_OVERVIEW;
      m_theme=NOAT_M10RC2_THEME_DARK;
      m_initialized=false;
      m_force=true;
      m_x=12; m_y=24; m_w=720; m_h=520;
      m_stress_iterations=0;
      m_last_frame_us=0;
      m_render_sum_us=0;
     }

   bool Initialize(const int x,const int y,const int w,const int h,
                   const int font,const int stress_iterations)
     {
      m_x=x; m_y=y; m_w=w; m_h=h;
      m_stress_iterations=MathMax(0,stress_iterations);
      m_renderer.Initialize(0,"NOAT_M10RC2_",x,y,w,h,font);
      m_initialized=true;
      m_force=true;
      Print("NOAT M10 RC2: END-TO-END PRESENTATION HOST ONLINE");
      Print("NOAT M10 RC2: DSL + COMPONENTS + AUTOLAYOUT + RENDERMODEL + THEME");
      Print("NOAT M10 RC2: keys TAB/F1/F2/F3/F4, T theme, R reset");
      return true;
     }

   void Shutdown(void)
     {
      if(!m_initialized) return;
      m_renderer.Shutdown();
      m_initialized=false;
      Print("NOAT M10 RC2: shutdown");
     }

   void Reset(void)
     {
      m_adapter.ResetExtremes();
      ZeroMemory(m_profile);
      m_last_frame_us=0;
      m_render_sum_us=0;
      m_force=true;
      Print("NOAT M10 RC2: profiler and PNL extremes reset");
     }

   void Update(void)
     {
      if(!m_initialized) return;
      ulong total_start=GetMicrosecondCount();

      if(m_last_frame_us>0)
        {
         m_profile.frame_interval_us=total_start-m_last_frame_us;
         m_profile.fps=(m_profile.frame_interval_us>0 ? 1000000.0/(double)m_profile.frame_interval_us : 0.0);
        }
      m_last_frame_us=total_start;

      ulong t=GetMicrosecondCount();
      if(!m_adapter.Capture(m_snapshot)) return;
      m_profile.snapshot_us=GetMicrosecondCount()-t;
      m_profile.ticks++;

      UpdateStats();

      t=GetMicrosecondCount();
      m_composer.Compose(m_builder,m_page,m_theme,m_snapshot,m_profile);
      m_profile.build_us=GetMicrosecondCount()-t;

      t=GetMicrosecondCount();
      int count=m_layout.Build(m_builder,m_nodes,m_x,m_y,m_w,m_h);
      m_model.Set(m_nodes,count);
      m_profile.layout_us=GetMicrosecondCount()-t;

      t=GetMicrosecondCount();
      bool rendered=m_renderer.Render(m_model,m_theme,Footer(),m_force);
      m_profile.render_us=GetMicrosecondCount()-t;
      m_force=false;

      if(rendered)
        {
         m_render_sum_us+=m_profile.render_us;
         long render_count=MathMax(1,m_renderer.Renders());
         m_profile.avg_render_us=m_render_sum_us/(ulong)render_count;
         if(m_profile.render_us>m_profile.peak_render_us)
            m_profile.peak_render_us=m_profile.render_us;
        }

      for(int i=0;i<m_stress_iterations;i++)
         m_renderer.Render(m_model,m_theme,Footer(),false);

      UpdateStats();
      m_profile.total_us=GetMicrosecondCount()-total_start;
     }

   void SetPage(const ENUM_NOAT_M10RC2_PAGE page)
     {
      m_page=page;
      m_force=true;
      Print("NOAT M10 RC2: page=",EnumToString(page));
     }

   void NextPage(void)
     {
      int page=(int)m_page+1;
      if(page>3) page=0;
      SetPage((ENUM_NOAT_M10RC2_PAGE)page);
     }

   void ToggleTheme(void)
     {
      m_theme=(m_theme==NOAT_M10RC2_THEME_DARK ?
               NOAT_M10RC2_THEME_LIGHT : NOAT_M10RC2_THEME_DARK);
      m_force=true;
      Print("NOAT M10 RC2: theme=",EnumToString(m_theme));
     }

   void HandleChartEvent(const int id,const long &lparam,
                         const double &dparam,const string &sparam)
     {
      if(id!=CHARTEVENT_KEYDOWN) return;
      int key=(int)lparam;

      if(key==9) NextPage();
      else if(key==112) SetPage(NOAT_M10RC2_PAGE_OVERVIEW);
      else if(key==113) SetPage(NOAT_M10RC2_PAGE_RISK);
      else if(key==114) SetPage(NOAT_M10RC2_PAGE_PNL_LOST);
      else if(key==115) SetPage(NOAT_M10RC2_PAGE_DEBUG);
      else if(key==84) ToggleTheme();
      else if(key==82) Reset();
     }
  };

#endif
