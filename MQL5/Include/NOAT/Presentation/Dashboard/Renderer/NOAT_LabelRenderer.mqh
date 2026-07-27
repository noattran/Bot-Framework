#ifndef __NOAT_LABEL_RENDERER_RC2_MQH__
#define __NOAT_LABEL_RENDERER_RC2_MQH__

#include "NOAT_ObjectManager.mqh"
#include "NOAT_RenderColorResolver.mqh"
#include "../Widgets/NOAT_LabelWidget.mqh"

#define NOAT_LABEL_RENDER_PADDING_X 4
#define NOAT_LABEL_RENDER_PADDING_Y 2
#define NOAT_LABEL_RENDER_APPROX_CHAR_FACTOR 0.58

class CNOAT_LabelRenderer
{
private:
   CNOAT_ObjectManager *m_manager;
   bool m_initialized;
   string m_last_error;

   string ResolveFont(CNOAT_LabelWidget &widget)
   {
      // RC2 uses stable fallback names and avoids assuming "Arial Bold"
      // exists on every terminal.
      if(widget.IsBold())
         return "Arial";

      return widget.FontName();
   }

   string Ellipsize(const string text,
                    const int width,
                    const int font_size)
   {
      if(width<=0 || font_size<=0)
         return "";

      const double approximate_char_width=
         (double)font_size*NOAT_LABEL_RENDER_APPROX_CHAR_FACTOR;

      int max_chars=(int)MathFloor((double)width/approximate_char_width);

      if(max_chars<1)
         return "";

      if(StringLen(text)<=max_chars)
         return text;

      if(max_chars<=3)
         return StringSubstr(text,0,max_chars);

      return StringSubstr(text,0,max_chars-3)+"...";
   }

   ENUM_ANCHOR_POINT ResolveAnchor(CNOAT_LabelWidget &widget)
   {
      if(widget.TextAlignment()==NOAT_LABEL_TEXT_ALIGN_CENTER)
         return ANCHOR_CENTER;

      if(widget.TextAlignment()==NOAT_LABEL_TEXT_ALIGN_RIGHT)
         return ANCHOR_RIGHT;

      return ANCHOR_LEFT;
   }

   int ResolveX(CNOAT_LabelWidget &widget)
   {
      if(widget.TextAlignment()==NOAT_LABEL_TEXT_ALIGN_CENTER)
         return widget.X()+(widget.Width()/2);

      if(widget.TextAlignment()==NOAT_LABEL_TEXT_ALIGN_RIGHT)
         return widget.X()+widget.Width()-NOAT_LABEL_RENDER_PADDING_X;

      return widget.X()+NOAT_LABEL_RENDER_PADDING_X;
   }

   int ResolveY(CNOAT_LabelWidget &widget)
   {
      return widget.Y()+(widget.Height()/2)+NOAT_LABEL_RENDER_PADDING_Y;
   }

public:
   CNOAT_LabelRenderer(void)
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

   bool Render(CNOAT_LabelWidget &widget)
   {
      if(!m_initialized || m_manager==NULL)
      {
         m_last_error="Label renderer is not initialized";
         return false;
      }

      const string object_name=m_manager.BuildName(widget.Id(),"TEXT");

      if(!widget.IsVisible())
         return m_manager.DeleteObject(object_name);

      const int content_width=
         widget.Width()-(NOAT_LABEL_RENDER_PADDING_X*2);

      const string display_text=
         Ellipsize(widget.Text(),content_width,widget.FontSize());

      if(!m_manager.SetLabel(
            object_name,
            ResolveX(widget),
            ResolveY(widget),
            display_text,
            ResolveFont(widget),
            widget.FontSize(),
            NOAT_ResolveColorToken(widget.ColorToken()),
            ResolveAnchor(widget)))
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
