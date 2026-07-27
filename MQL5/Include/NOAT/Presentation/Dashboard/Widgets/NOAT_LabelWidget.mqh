#ifndef __NOAT_LABEL_WIDGET_MQH__
#define __NOAT_LABEL_WIDGET_MQH__

//+------------------------------------------------------------------+
//| NOAT Framework                                                   |
//| Product Version   : 1.00                                         |
//| Module            : Dashboard / Widget                           |
//| Commit            : M08-002-008 RC1                              |
//| File              : NOAT_LabelWidget.mqh                         |
//|                                                                  |
//| Responsibility: label-specific text and typography state.        |
//| Inherits lifecycle, geometry, ownership, dirty and revision      |
//| behavior from CNOAT_WidgetBase RC2.                              |
//|                                                                  |
//| No Chart Object creation.                                        |
//| No Renderer dependency.                                          |
//| No Theme resolution.                                             |
//+------------------------------------------------------------------+

#include "NOAT_WidgetBase.mqh"

#define NOAT_LABEL_DEFAULT_FONT_NAME   "Arial"
#define NOAT_LABEL_DEFAULT_FONT_SIZE   10
#define NOAT_LABEL_DEFAULT_COLOR_TOKEN "TEXT_PRIMARY"

enum ENUM_NOAT_LABEL_TEXT_ALIGN
{
   NOAT_LABEL_TEXT_ALIGN_LEFT=0,
   NOAT_LABEL_TEXT_ALIGN_CENTER,
   NOAT_LABEL_TEXT_ALIGN_RIGHT
};

enum ENUM_NOAT_LABEL_MUTATION_REASON
{
   NOAT_LABEL_MUTATION_NONE=0,
   NOAT_LABEL_MUTATION_INITIALIZED,
   NOAT_LABEL_MUTATION_SHUTDOWN,
   NOAT_LABEL_MUTATION_TEXT,
   NOAT_LABEL_MUTATION_FONT_NAME,
   NOAT_LABEL_MUTATION_FONT_SIZE,
   NOAT_LABEL_MUTATION_BOLD,
   NOAT_LABEL_MUTATION_ITALIC,
   NOAT_LABEL_MUTATION_ALIGNMENT,
   NOAT_LABEL_MUTATION_COLOR_TOKEN
};

class CNOAT_LabelWidget : public CNOAT_WidgetBase
{
private:
   string                          m_text;
   string                          m_font_name;
   int                             m_font_size;
   bool                            m_bold;
   bool                            m_italic;
   ENUM_NOAT_LABEL_TEXT_ALIGN      m_alignment;
   string                          m_color_token;
   ENUM_NOAT_LABEL_MUTATION_REASON m_last_label_mutation;
   string                          m_label_error;

   string NormalizeFontName(const string value)
   {
      string result=value;
      StringTrimLeft(result);
      StringTrimRight(result);
      return result;
   }

   string NormalizeColorToken(const string value)
   {
      string result=value;
      StringTrimLeft(result);
      StringTrimRight(result);
      StringToUpper(result);
      return result;
   }

   void ClearLabelError(void)
   {
      m_label_error="";
   }

   void SetLabelError(const string message)
   {
      m_label_error=message;
   }

   bool TouchLabelState(const ENUM_NOAT_LABEL_MUTATION_REASON reason)
   {
      if(!MarkStateDirty())
      {
         SetLabelError(LastError());
         return false;
      }

      m_last_label_mutation=reason;
      ClearLabelError();
      return true;
   }

   bool TouchLabelLayout(const ENUM_NOAT_LABEL_MUTATION_REASON reason)
   {
      if(!MarkLayoutDirty())
      {
         SetLabelError(LastError());
         return false;
      }

      m_last_label_mutation=reason;
      ClearLabelError();
      return true;
   }

public:
   CNOAT_LabelWidget(void)
   {
      m_text="";
      m_font_name=NOAT_LABEL_DEFAULT_FONT_NAME;
      m_font_size=NOAT_LABEL_DEFAULT_FONT_SIZE;
      m_bold=false;
      m_italic=false;
      m_alignment=NOAT_LABEL_TEXT_ALIGN_LEFT;
      m_color_token=NOAT_LABEL_DEFAULT_COLOR_TOKEN;
      m_last_label_mutation=NOAT_LABEL_MUTATION_NONE;
      m_label_error="";
   }

   virtual ~CNOAT_LabelWidget(void)
   {
      Shutdown();
   }

   bool Initialize(const string widget_id,
                   const string text="")
   {
      if(!CNOAT_WidgetBase::Initialize(widget_id,
                                       NOAT_WIDGET_TYPE_LABEL))
      {
         SetLabelError(CNOAT_WidgetBase::LastError());
         return false;
      }

      m_text=text;
      m_font_name=NOAT_LABEL_DEFAULT_FONT_NAME;
      m_font_size=NOAT_LABEL_DEFAULT_FONT_SIZE;
      m_bold=false;
      m_italic=false;
      m_alignment=NOAT_LABEL_TEXT_ALIGN_LEFT;
      m_color_token=NOAT_LABEL_DEFAULT_COLOR_TOKEN;
      m_last_label_mutation=NOAT_LABEL_MUTATION_INITIALIZED;
      ClearLabelError();
      return true;
   }

   virtual bool Shutdown(void)
   {
      m_text="";
      m_font_name=NOAT_LABEL_DEFAULT_FONT_NAME;
      m_font_size=NOAT_LABEL_DEFAULT_FONT_SIZE;
      m_bold=false;
      m_italic=false;
      m_alignment=NOAT_LABEL_TEXT_ALIGN_LEFT;
      m_color_token=NOAT_LABEL_DEFAULT_COLOR_TOKEN;
      m_last_label_mutation=NOAT_LABEL_MUTATION_SHUTDOWN;
      ClearLabelError();

      return CNOAT_WidgetBase::Shutdown();
   }

   bool SetText(const string text)
   {
      if(!IsInitialized())
      {
         SetLabelError("Label widget is not initialized");
         return false;
      }

      if(m_text==text)
      {
         ClearLabelError();
         return true;
      }

      m_text=text;
      return TouchLabelState(NOAT_LABEL_MUTATION_TEXT);
   }

   bool SetFontName(const string font_name)
   {
      if(!IsInitialized())
      {
         SetLabelError("Label widget is not initialized");
         return false;
      }

      const string normalized=NormalizeFontName(font_name);
      if(normalized=="")
      {
         SetLabelError("Font name is empty");
         return false;
      }

      if(m_font_name==normalized)
      {
         ClearLabelError();
         return true;
      }

      m_font_name=normalized;
      return TouchLabelLayout(NOAT_LABEL_MUTATION_FONT_NAME);
   }

   bool SetFontSize(const int font_size)
   {
      if(!IsInitialized())
      {
         SetLabelError("Label widget is not initialized");
         return false;
      }

      if(font_size<=0)
      {
         SetLabelError("Font size must be greater than zero");
         return false;
      }

      if(m_font_size==font_size)
      {
         ClearLabelError();
         return true;
      }

      m_font_size=font_size;
      return TouchLabelLayout(NOAT_LABEL_MUTATION_FONT_SIZE);
   }

   bool SetBold(const bool bold)
   {
      if(!IsInitialized())
      {
         SetLabelError("Label widget is not initialized");
         return false;
      }

      if(m_bold==bold)
      {
         ClearLabelError();
         return true;
      }

      m_bold=bold;
      return TouchLabelLayout(NOAT_LABEL_MUTATION_BOLD);
   }

   bool SetItalic(const bool italic)
   {
      if(!IsInitialized())
      {
         SetLabelError("Label widget is not initialized");
         return false;
      }

      if(m_italic==italic)
      {
         ClearLabelError();
         return true;
      }

      m_italic=italic;
      return TouchLabelLayout(NOAT_LABEL_MUTATION_ITALIC);
   }

   bool SetTextAlignment(const ENUM_NOAT_LABEL_TEXT_ALIGN alignment)
   {
      if(!IsInitialized())
      {
         SetLabelError("Label widget is not initialized");
         return false;
      }

      if(alignment<NOAT_LABEL_TEXT_ALIGN_LEFT ||
         alignment>NOAT_LABEL_TEXT_ALIGN_RIGHT)
      {
         SetLabelError("Text alignment is invalid");
         return false;
      }

      if(m_alignment==alignment)
      {
         ClearLabelError();
         return true;
      }

      m_alignment=alignment;
      return TouchLabelLayout(NOAT_LABEL_MUTATION_ALIGNMENT);
   }

   bool SetColorToken(const string color_token)
   {
      if(!IsInitialized())
      {
         SetLabelError("Label widget is not initialized");
         return false;
      }

      const string normalized=NormalizeColorToken(color_token);
      if(normalized=="")
      {
         SetLabelError("Color token is empty");
         return false;
      }

      if(m_color_token==normalized)
      {
         ClearLabelError();
         return true;
      }

      m_color_token=normalized;
      return TouchLabelState(NOAT_LABEL_MUTATION_COLOR_TOKEN);
   }

   string Text(void)
   {
      return m_text;
   }

   string FontName(void)
   {
      return m_font_name;
   }

   int FontSize(void)
   {
      return m_font_size;
   }

   bool IsBold(void)
   {
      return m_bold;
   }

   bool IsItalic(void)
   {
      return m_italic;
   }

   ENUM_NOAT_LABEL_TEXT_ALIGN TextAlignment(void)
   {
      return m_alignment;
   }

   string ColorToken(void)
   {
      return m_color_token;
   }

   ENUM_NOAT_LABEL_MUTATION_REASON LastLabelMutation(void)
   {
      return m_last_label_mutation;
   }

   string LastLabelMutationText(void)
   {
      switch(m_last_label_mutation)
      {
         case NOAT_LABEL_MUTATION_INITIALIZED: return "INITIALIZED";
         case NOAT_LABEL_MUTATION_SHUTDOWN:    return "SHUTDOWN";
         case NOAT_LABEL_MUTATION_TEXT:        return "TEXT";
         case NOAT_LABEL_MUTATION_FONT_NAME:   return "FONT_NAME";
         case NOAT_LABEL_MUTATION_FONT_SIZE:   return "FONT_SIZE";
         case NOAT_LABEL_MUTATION_BOLD:        return "BOLD";
         case NOAT_LABEL_MUTATION_ITALIC:      return "ITALIC";
         case NOAT_LABEL_MUTATION_ALIGNMENT:   return "ALIGNMENT";
         case NOAT_LABEL_MUTATION_COLOR_TOKEN: return "COLOR_TOKEN";
         default:                              return "NONE";
      }
   }

   string LastLabelError(void)
   {
      return m_label_error;
   }
};

#endif // __NOAT_LABEL_WIDGET_MQH__
