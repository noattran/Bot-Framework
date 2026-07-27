#ifndef __NOAT_M10RC2_RENDERER_MQH__
#define __NOAT_M10RC2_RENDERER_MQH__

#include "NOAT_M10RC2_Types.mqh"
#include "NOAT_M10RC2_Theme.mqh"
#include "NOAT_M10RC2_ObjectManager.mqh"
#include "NOAT_M10RC2_RenderModel.mqh"

class CNOAT_M10RC2_Renderer
  {
private:
   CNOAT_M10RC2_ObjectManager m_objects;
   CNOAT_M10RC2_Theme m_theme;
   int m_x,m_y,m_w,m_h,m_font;
   long m_last_model_revision;
   ENUM_NOAT_M10RC2_THEME m_last_theme;
   long m_renders;
   long m_skips;

   void HideSlot(const int i)
     {
      string stem="C"+IntegerToString(i);
      m_objects.Hide(stem);
      m_objects.Hide(stem+"_CAP");
      m_objects.Hide(stem+"_VAL");
      m_objects.Hide(stem+"_DET");
      m_objects.Hide(stem+"_TRACK");
      m_objects.Hide(stem+"_FILL");
     }

   void DrawTitle(const int i,const SNOAT_M10RC2_RenderNode &n)
     {
      string stem="C"+IntegerToString(i);
      m_objects.Panel(stem,n.x,n.y,n.w,n.h,m_theme.Header(),m_theme.Border());
      m_objects.Label(stem+"_CAP",n.caption,n.x+18,n.y+13,m_font+2,m_theme.Accent());
      m_objects.Label(stem+"_DET",n.detail,n.x+n.w-235,n.y+16,m_font-1,m_theme.Muted());
      m_objects.Hide(stem+"_VAL");
      m_objects.Hide(stem+"_TRACK");
      m_objects.Hide(stem+"_FILL");
     }

   void DrawMetric(const int i,const SNOAT_M10RC2_RenderNode &n)
     {
      string stem="C"+IntegerToString(i);
      m_objects.Panel(stem,n.x,n.y,n.w,n.h,m_theme.Card(),m_theme.Border());
      m_objects.Label(stem+"_CAP",n.caption,n.x+14,n.y+11,m_font-1,m_theme.Muted());
      m_objects.Label(stem+"_VAL",n.value,n.x+14,n.y+34,m_font+2,m_theme.Tone(n.tone));
      if(n.detail!="")
         m_objects.Label(stem+"_DET",n.detail,n.x+14,n.y+n.h-20,m_font-2,m_theme.Muted());
      else m_objects.Hide(stem+"_DET");
      m_objects.Hide(stem+"_TRACK");
      m_objects.Hide(stem+"_FILL");
     }

   void DrawStatus(const int i,const SNOAT_M10RC2_RenderNode &n)
     {
      string stem="C"+IntegerToString(i);
      m_objects.Panel(stem,n.x,n.y,n.w,n.h,m_theme.CardAlt(),m_theme.Border());
      m_objects.Label(stem+"_CAP",n.caption,n.x+14,n.y+10,m_font-1,m_theme.Muted());
      m_objects.Label(stem+"_VAL",n.value,n.x+14,n.y+32,m_font+3,m_theme.Tone(n.tone));
      m_objects.Label(stem+"_DET",n.detail,n.x+112,n.y+38,m_font-1,m_theme.Text());
      m_objects.Hide(stem+"_TRACK");
      m_objects.Hide(stem+"_FILL");
     }

   void DrawProgress(const int i,const SNOAT_M10RC2_RenderNode &n)
     {
      string stem="C"+IntegerToString(i);
      m_objects.Panel(stem,n.x,n.y,n.w,n.h,m_theme.Card(),m_theme.Border());
      m_objects.Label(stem+"_CAP",n.caption,n.x+14,n.y+9,m_font-1,m_theme.Muted());
      m_objects.Label(stem+"_VAL",n.value,n.x+n.w-95,n.y+9,m_font,m_theme.Tone(n.tone));

      int track_x=n.x+14;
      int track_y=n.y+38;
      int track_w=n.w-28;
      int fill_w=(int)MathRound(track_w*MathMax(0.0,MathMin(100.0,n.progress))/100.0);
      m_objects.Panel(stem+"_TRACK",track_x,track_y,track_w,12,m_theme.ProgressTrack(),m_theme.ProgressTrack());
      if(fill_w>0)
         m_objects.Panel(stem+"_FILL",track_x,track_y,fill_w,12,m_theme.Tone(n.tone),m_theme.Tone(n.tone));
      else m_objects.Hide(stem+"_FILL");

      if(n.detail!="")
         m_objects.Label(stem+"_DET",n.detail,n.x+14,n.y+n.h-20,m_font-2,m_theme.Muted());
      else m_objects.Hide(stem+"_DET");
     }

   void DrawText(const int i,const SNOAT_M10RC2_RenderNode &n)
     {
      string stem="C"+IntegerToString(i);
      m_objects.Panel(stem,n.x,n.y,n.w,n.h,m_theme.Card(),m_theme.Border());
      m_objects.Label(stem+"_CAP",n.caption,n.x+14,n.y+10,m_font-1,m_theme.Muted());
      m_objects.Label(stem+"_VAL",n.value,n.x+14,n.y+34,m_font,m_theme.Tone(n.tone));
      m_objects.Hide(stem+"_DET");
      m_objects.Hide(stem+"_TRACK");
      m_objects.Hide(stem+"_FILL");
     }

public:
   CNOAT_M10RC2_Renderer(void)
     {
      m_x=12; m_y=24; m_w=720; m_h=520; m_font=11;
      m_last_model_revision=-1;
      m_last_theme=(ENUM_NOAT_M10RC2_THEME)-1;
      m_renders=0;
      m_skips=0;
     }

   void Initialize(const long chart_id,const string prefix,
                   const int x,const int y,const int w,const int h,const int font)
     {
      m_objects.Initialize(chart_id,prefix);
      m_x=x; m_y=y; m_w=w; m_h=h; m_font=font;
      m_last_model_revision=-1;
      m_last_theme=(ENUM_NOAT_M10RC2_THEME)-1;
      m_renders=0;
      m_skips=0;
     }

   void Shutdown(void) { m_objects.DeleteAll(); }
   long Renders(void) const { return m_renders; }
   long Skips(void) const { return m_skips; }
   long Creates(void) const { return m_objects.Creates(); }
   long Updates(void) const { return m_objects.Updates(); }

   void ObjectStats(int &total,int &visible,int &hidden,int &labels,int &panels) const
     {
      m_objects.Count(total,visible,hidden,labels,panels);
     }

   bool Render(const CNOAT_M10RC2_RenderModel &model,
               const ENUM_NOAT_M10RC2_THEME theme,
               const string footer,
               const bool force=false)
     {
      if(!force && model.Revision()==m_last_model_revision && theme==m_last_theme)
        {
         m_skips++;
         return false;
        }

      m_theme.Set(theme);
      m_objects.Panel("CANVAS",m_x,m_y,m_w,m_h,m_theme.Canvas(),m_theme.Border());

      int count=model.Count();
      for(int i=0;i<count;i++)
        {
         SNOAT_M10RC2_RenderNode n;
         if(!model.Get(i,n) || !n.visible)
           {
            HideSlot(i);
            continue;
           }

         if(n.type==NOAT_M10RC2_COMPONENT_TITLE) DrawTitle(i,n);
         else if(n.type==NOAT_M10RC2_COMPONENT_STATUS) DrawStatus(i,n);
         else if(n.type==NOAT_M10RC2_COMPONENT_PROGRESS) DrawProgress(i,n);
         else if(n.type==NOAT_M10RC2_COMPONENT_TEXT) DrawText(i,n);
         else DrawMetric(i,n);
        }

      for(int i=count;i<NOAT_M10RC2_MAX_COMPONENTS;i++) HideSlot(i);

      m_objects.Panel("FOOTER_BG",m_x+1,m_y+m_h-33,m_w-2,32,m_theme.Header(),m_theme.Border());
      m_objects.Label("FOOTER_TEXT",footer,m_x+16,m_y+m_h-24,m_font-2,m_theme.Muted());

      ChartRedraw();
      m_last_model_revision=model.Revision();
      m_last_theme=theme;
      m_renders++;
      return true;
     }
  };

#endif
