#ifndef __NOAT_PROGRESS_RENDERER_RC2_MQH__
#define __NOAT_PROGRESS_RENDERER_RC2_MQH__

#include "NOAT_ObjectManager.mqh"
#include "NOAT_RenderColorResolver.mqh"
#include "../Widgets/NOAT_ProgressWidget.mqh"

#define NOAT_PROGRESS_BAR_HEIGHT 12
#define NOAT_PROGRESS_TEXT_GAP 4

class CNOAT_ProgressRenderer
{
private:
   CNOAT_ObjectManager *m_manager;
   bool m_initialized;
   string m_last_error;

   color ResolveFillColor(CNOAT_ProgressWidget &widget)
   {
      const double percent=widget.Percent();

      if(percent<60.0)
         return NOAT_ResolveColorToken("PROGRESS_LOW");

      if(percent<80.0)
         return NOAT_ResolveColorToken("PROGRESS_MEDIUM");

      if(percent<90.0)
         return NOAT_ResolveColorToken("PROGRESS_HIGH");

      return NOAT_ResolveColorToken("PROGRESS_CRITICAL");
   }

public:
   CNOAT_ProgressRenderer(void)
   {
      m_manager=NULL;
      m_initialized=false;
      m_last_error="";
   }

   bool Initialize(CNOAT_ObjectManager &manager)
   {
      if(m_initialized || !manager.IsInitialized())
         return false;

      m_manager=&manager;
      m_initialized=true;
      return true;
   }

   bool Shutdown(void)
   {
      m_manager=NULL;
      m_initialized=false;
      m_last_error="";
      return true;
   }

   bool Render(CNOAT_ProgressWidget &widget)
   {
      if(!m_initialized || m_manager==NULL)
      {
         m_last_error="Progress renderer is not initialized";
         return false;
      }

      const string track_name=m_manager.BuildName(widget.Id(),"TRACK");
      const string fill_name=m_manager.BuildName(widget.Id(),"FILL");
      const string text_name=m_manager.BuildName(widget.Id(),"TEXT");

      if(!widget.IsVisible())
      {
         m_manager.DeleteObject(track_name);
         m_manager.DeleteObject(fill_name);
         m_manager.DeleteObject(text_name);
         return true;
      }

      const int bar_y=widget.Y();
      const int bar_height=
         MathMin(widget.Height(),NOAT_PROGRESS_BAR_HEIGHT);

      const color track_color=
         NOAT_ResolveColorToken("PROGRESS_TRACK");

      if(!m_manager.SetRectangle(
            track_name,
            widget.X(),
            bar_y,
            widget.Width(),
            bar_height,
            track_color,
            NOAT_ResolveColorToken("BORDER_SOFT")))
      {
         m_last_error=m_manager.LastError();
         return false;
      }

      int fill_width=
         (int)MathRound(widget.Width()*widget.Fraction());

      if(fill_width<0)
         fill_width=0;

      if(fill_width>widget.Width())
         fill_width=widget.Width();

      if(fill_width>0)
      {
         const color fill_color=ResolveFillColor(widget);

         if(!m_manager.SetRectangle(
               fill_name,
               widget.X(),
               bar_y,
               fill_width,
               bar_height,
               fill_color,
               fill_color))
         {
            m_last_error=m_manager.LastError();
            return false;
         }
      }
      else
      {
         m_manager.DeleteObject(fill_name);
      }

      if(widget.ShowText())
      {
         if(!m_manager.SetLabel(
               text_name,
               widget.X()+widget.Width(),
               bar_y+bar_height+NOAT_PROGRESS_TEXT_GAP,
               widget.DisplayText(),
               "Arial",
               9,
               clrWhite,
               ANCHOR_RIGHT_UPPER))
         {
            m_last_error=m_manager.LastError();
            return false;
         }
      }
      else
      {
         m_manager.DeleteObject(text_name);
      }

      m_last_error="";
      return true;
   }

   string LastError(void){ return m_last_error; }
};

#endif
