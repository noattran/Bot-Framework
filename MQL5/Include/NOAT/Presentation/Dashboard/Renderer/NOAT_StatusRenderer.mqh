#ifndef __NOAT_STATUS_RENDERER_RC2_MQH__
#define __NOAT_STATUS_RENDERER_RC2_MQH__

#include "NOAT_ObjectManager.mqh"
#include "NOAT_RenderColorResolver.mqh"
#include "../Widgets/NOAT_StatusWidget.mqh"

#define NOAT_STATUS_RENDER_HEIGHT 22
#define NOAT_STATUS_ICON_WIDTH 18

class CNOAT_StatusRenderer
{
private:
   CNOAT_ObjectManager *m_manager;
   bool m_initialized;
   string m_last_error;

   color ResolveBackground(CNOAT_StatusWidget &widget)
   {
      switch(widget.Status())
      {
         case NOAT_STATUS_PASS:
            return NOAT_ResolveColorToken("BG_PASS");

         case NOAT_STATUS_WAIT:
            return NOAT_ResolveColorToken("BG_WAIT");

         case NOAT_STATUS_BLOCK:
            return NOAT_ResolveColorToken("BG_BLOCK");

         case NOAT_STATUS_WARNING:
            return NOAT_ResolveColorToken("BG_WARNING");

         case NOAT_STATUS_ERROR:
            return NOAT_ResolveColorToken("BG_ERROR");

         case NOAT_STATUS_OFFLINE:
            return NOAT_ResolveColorToken("BG_OFFLINE");

         default:
            return NOAT_ResolveColorToken("BG_STATUS");
      }
   }

   string ResolveIcon(CNOAT_StatusWidget &widget)
   {
      // ASCII-safe fallback for consistent MT5 terminals.
      switch(widget.Status())
      {
         case NOAT_STATUS_PASS: return "OK";
         case NOAT_STATUS_WAIT: return "!";
         case NOAT_STATUS_BLOCK: return "X";
         case NOAT_STATUS_WARNING: return "!";
         case NOAT_STATUS_ERROR: return "X";
         case NOAT_STATUS_OFFLINE: return "-";
         default: return "?";
      }
   }

public:
   CNOAT_StatusRenderer(void)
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

   bool Render(CNOAT_StatusWidget &widget)
   {
      if(!m_initialized || m_manager==NULL)
      {
         m_last_error="Status renderer is not initialized";
         return false;
      }

      const string bg_name=m_manager.BuildName(widget.Id(),"BG");
      const string icon_name=m_manager.BuildName(widget.Id(),"ICON");
      const string status_name=m_manager.BuildName(widget.Id(),"STATUS");
      const string message_name=m_manager.BuildName(widget.Id(),"MESSAGE");

      if(!widget.IsVisible())
      {
         m_manager.DeleteObject(bg_name);
         m_manager.DeleteObject(icon_name);
         m_manager.DeleteObject(status_name);
         m_manager.DeleteObject(message_name);
         return true;
      }

      const int render_height=
         MathMin(widget.Height(),NOAT_STATUS_RENDER_HEIGHT);

      const int render_y=
         widget.Y()+((widget.Height()-render_height)/2);

      const color bg=ResolveBackground(widget);
      const color border=NOAT_ResolveColorToken("BORDER_SOFT");

      if(!m_manager.SetRectangle(
            bg_name,
            widget.X(),
            render_y,
            widget.Width(),
            render_height,
            bg,
            border))
      {
         m_last_error=m_manager.LastError();
         return false;
      }

      if(!m_manager.SetLabel(
            icon_name,
            widget.X()+8,
            render_y+(render_height/2)+1,
            ResolveIcon(widget),
            "Arial",
            9,
            clrWhite,
            ANCHOR_LEFT))
      {
         m_last_error=m_manager.LastError();
         return false;
      }

      if(!m_manager.SetLabel(
            status_name,
            widget.X()+NOAT_STATUS_ICON_WIDTH+8,
            render_y+6,
            widget.StatusText(),
            "Arial",
            9,
            clrWhite,
            ANCHOR_LEFT_UPPER))
      {
         m_last_error=m_manager.LastError();
         return false;
      }

      if(widget.Message()!="")
      {
         if(!m_manager.SetLabel(
               message_name,
               widget.X()+NOAT_STATUS_ICON_WIDTH+8,
               render_y+16,
               widget.Message(),
               "Arial",
               8,
               C'220,225,235',
               ANCHOR_LEFT_UPPER))
         {
            m_last_error=m_manager.LastError();
            return false;
         }
      }
      else
      {
         m_manager.DeleteObject(message_name);
      }

      m_last_error="";
      return true;
   }

   string LastError(void){ return m_last_error; }
};

#endif
