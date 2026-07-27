#ifndef __NOAT_VALUE_RENDERER_RC2_MQH__
#define __NOAT_VALUE_RENDERER_RC2_MQH__

#include "NOAT_ObjectManager.mqh"
#include "NOAT_RenderColorResolver.mqh"
#include "../Widgets/NOAT_ValueWidget.mqh"

#define NOAT_VALUE_RENDER_PADDING_X 4
#define NOAT_VALUE_RENDER_FONT_SIZE 11

class CNOAT_ValueRenderer
{
private:
   CNOAT_ObjectManager *m_manager;
   bool m_initialized;
   string m_last_error;

   string FormatDisplay(CNOAT_ValueWidget &widget)
   {
      if(!widget.IsValueValid())
         return widget.FallbackText();

      const string unit=widget.Unit();
      const string prefix=widget.Prefix();
      const string suffix=widget.Suffix();
      const string number=widget.FormattedValue();

      if(unit=="USD" || unit=="$")
         return "$"+number;

      if(unit=="%")
         return number+"%";

      string result=prefix+number+suffix;

      if(unit!="")
         result+=" "+unit;

      return result;
   }

public:
   CNOAT_ValueRenderer(void)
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

   bool Render(CNOAT_ValueWidget &widget)
   {
      if(!m_initialized || m_manager==NULL)
      {
         m_last_error="Value renderer is not initialized";
         return false;
      }

      const string label_name=m_manager.BuildName(widget.Id(),"LABEL");
      const string value_name=m_manager.BuildName(widget.Id(),"VALUE");

      if(!widget.IsVisible())
      {
         m_manager.DeleteObject(label_name);
         m_manager.DeleteObject(value_name);
         return true;
      }

      const int center_y=widget.Y()+(widget.Height()/2)+1;

      if(widget.Label()!="")
      {
         if(!m_manager.SetLabel(
               label_name,
               widget.X()+NOAT_VALUE_RENDER_PADDING_X,
               center_y,
               widget.Label(),
               "Arial",
               NOAT_VALUE_RENDER_FONT_SIZE,
               NOAT_ResolveColorToken("TEXT_MUTED"),
               ANCHOR_LEFT))
         {
            m_last_error=m_manager.LastError();
            return false;
         }
      }
      else
      {
         m_manager.DeleteObject(label_name);
      }

      if(!m_manager.SetLabel(
            value_name,
            widget.X()+widget.Width()-NOAT_VALUE_RENDER_PADDING_X,
            center_y,
            FormatDisplay(widget),
            "Arial",
            NOAT_VALUE_RENDER_FONT_SIZE,
            NOAT_ResolveColorToken(widget.ColorToken()),
            ANCHOR_RIGHT))
      {
         m_last_error=m_manager.LastError();
         return false;
      }

      m_last_error="";
      return true;
   }

   string LastError(void){ return m_last_error; }
};

#endif
