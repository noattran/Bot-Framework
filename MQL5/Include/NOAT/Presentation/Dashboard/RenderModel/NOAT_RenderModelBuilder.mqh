#ifndef __NOAT_RENDER_MODEL_BUILDER_MQH__
#define __NOAT_RENDER_MODEL_BUILDER_MQH__

#include "NOAT_LabelRenderModel.mqh"
#include "NOAT_ValueRenderModel.mqh"
#include "NOAT_StatusRenderModel.mqh"
#include "NOAT_ProgressRenderModel.mqh"

#include "../Widgets/NOAT_LabelWidget.mqh"
#include "../Widgets/NOAT_ValueWidget.mqh"
#include "../Widgets/NOAT_StatusWidget.mqh"
#include "../Widgets/NOAT_ProgressWidget.mqh"

#define NOAT_RENDER_LABEL_PADDING_X 4
#define NOAT_RENDER_LABEL_PADDING_Y 2
#define NOAT_RENDER_APPROX_CHAR_FACTOR 0.58
#define NOAT_RENDER_VALUE_PADDING_X 4
#define NOAT_RENDER_STATUS_HEIGHT 22
#define NOAT_RENDER_STATUS_ICON_WIDTH 18
#define NOAT_RENDER_PROGRESS_BAR_HEIGHT 12
#define NOAT_RENDER_PROGRESS_TEXT_GAP 4

class CNOAT_RenderModelBuilder
{
private:
   bool m_initialized;
   ulong m_build_count;
   ulong m_failed_count;
   string m_last_error;

   color ResolveColorToken(string token)
   {
      StringToUpper(token);

      if(token=="TEXT_PRIMARY") return clrWhite;
      if(token=="TEXT_ACCENT") return C'80,180,255';
      if(token=="TEXT_SUCCESS") return C'80,220,130';
      if(token=="TEXT_WARNING") return C'255,190,60';
      if(token=="TEXT_DANGER") return C'255,90,90';
      if(token=="TEXT_MUTED") return C'150,160,175';

      if(token=="BG_STATUS") return C'45,50,60';
      if(token=="BG_PASS") return C'25,100,60';
      if(token=="BG_WAIT") return C'120,85,20';
      if(token=="BG_BLOCK") return C'130,45,45';
      if(token=="BG_WARNING") return C'115,75,15';
      if(token=="BG_ERROR") return C'130,35,35';
      if(token=="BG_OFFLINE") return C'60,65,75';

      if(token=="PROGRESS_LOW") return C'55,165,255';
      if(token=="PROGRESS_MEDIUM") return C'255,190,60';
      if(token=="PROGRESS_HIGH") return C'255,135,45';
      if(token=="PROGRESS_CRITICAL") return C'255,90,90';
      if(token=="PROGRESS_TRACK") return C'55,60,70';

      if(token=="BORDER_SOFT") return C'75,85,100';

      return clrWhite;
   }

   ENUM_NOAT_RENDER_TEXT_ALIGN ConvertLabelAlignment(
      const ENUM_NOAT_LABEL_TEXT_ALIGN alignment)
   {
      if(alignment==NOAT_LABEL_TEXT_ALIGN_CENTER)
         return NOAT_RENDER_TEXT_ALIGN_CENTER;

      if(alignment==NOAT_LABEL_TEXT_ALIGN_RIGHT)
         return NOAT_RENDER_TEXT_ALIGN_RIGHT;

      return NOAT_RENDER_TEXT_ALIGN_LEFT;
   }

   string Ellipsize(const string text,
                    const int width,
                    const int font_size,
                    bool &clipped)
   {
      clipped=false;

      if(width<=0 || font_size<=0)
      {
         clipped=(text!="");
         return "";
      }

      const double approximate_char_width=
         (double)font_size*NOAT_RENDER_APPROX_CHAR_FACTOR;

      const int max_chars=
         (int)MathFloor((double)width/approximate_char_width);

      if(max_chars<1)
      {
         clipped=(text!="");
         return "";
      }

      if(StringLen(text)<=max_chars)
         return text;

      clipped=true;

      if(max_chars<=3)
         return StringSubstr(text,0,max_chars);

      return StringSubstr(text,0,max_chars-3)+"...";
   }

   string FormatValue(CNOAT_ValueWidget &widget)
   {
      if(!widget.IsValueValid())
         return widget.FallbackText();

      const string unit=widget.Unit();
      const string number=widget.FormattedValue();

      if(unit=="USD" || unit=="$")
         return "$"+number;

      if(unit=="%")
         return number+"%";

      string result=
         widget.Prefix()+number+widget.Suffix();

      if(unit!="")
         result+=" "+unit;

      return result;
   }

   color ResolveStatusBackground(
      const ENUM_NOAT_STATUS_CODE status)
   {
      switch(status)
      {
         case NOAT_STATUS_PASS:
            return ResolveColorToken("BG_PASS");

         case NOAT_STATUS_WAIT:
            return ResolveColorToken("BG_WAIT");

         case NOAT_STATUS_BLOCK:
            return ResolveColorToken("BG_BLOCK");

         case NOAT_STATUS_WARNING:
            return ResolveColorToken("BG_WARNING");

         case NOAT_STATUS_ERROR:
            return ResolveColorToken("BG_ERROR");

         case NOAT_STATUS_OFFLINE:
            return ResolveColorToken("BG_OFFLINE");

         default:
            return ResolveColorToken("BG_STATUS");
      }
   }

   string ResolveStatusIcon(
      const ENUM_NOAT_STATUS_CODE status)
   {
      switch(status)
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

   color ResolveProgressFill(const double percent)
   {
      if(percent<60.0)
         return ResolveColorToken("PROGRESS_LOW");

      if(percent<80.0)
         return ResolveColorToken("PROGRESS_MEDIUM");

      if(percent<90.0)
         return ResolveColorToken("PROGRESS_HIGH");

      return ResolveColorToken("PROGRESS_CRITICAL");
   }

   void FillMeta(SNOAT_RenderModelMeta &meta,
                 CNOAT_WidgetBase &widget,
                 const ENUM_NOAT_RENDER_MODEL_TYPE type)
   {
      meta.model_id=widget.Id();
      meta.model_type=type;
      meta.visible=widget.IsVisible();
      meta.enabled=widget.IsEnabled();
      meta.source_revision=widget.Revision();
   }

public:
   CNOAT_RenderModelBuilder(void)
   {
      m_initialized=false;
      m_build_count=0;
      m_failed_count=0;
      m_last_error="";
   }

   bool Initialize(void)
   {
      if(m_initialized)
      {
         m_last_error="RenderModelBuilder is already initialized";
         return false;
      }

      m_initialized=true;
      m_build_count=0;
      m_failed_count=0;
      m_last_error="";
      return true;
   }

   bool Shutdown(void)
   {
      m_initialized=false;
      m_build_count=0;
      m_failed_count=0;
      m_last_error="";
      return true;
   }

   bool Build(CNOAT_LabelWidget &widget,
              SNOAT_LabelRenderModel &model)
   {
      if(!m_initialized || !widget.IsInitialized())
      {
         m_failed_count++;
         m_last_error="Builder or LabelWidget is not initialized";
         return false;
      }

      NOAT_ResetLabelRenderModel(model);
      FillMeta(model.meta,widget,NOAT_RENDER_MODEL_LABEL);

      model.rect.x=widget.X();
      model.rect.y=widget.Y();
      model.rect.width=widget.Width();
      model.rect.height=widget.Height();

      model.padding_left=NOAT_RENDER_LABEL_PADDING_X;
      model.padding_top=NOAT_RENDER_LABEL_PADDING_Y;
      model.padding_right=NOAT_RENDER_LABEL_PADDING_X;
      model.padding_bottom=NOAT_RENDER_LABEL_PADDING_Y;

      model.text_style.font_name=widget.FontName();
      model.text_style.font_size=widget.FontSize();
      model.text_style.bold=widget.IsBold();
      model.text_style.italic=widget.IsItalic();
      model.text_style.foreground=
         ResolveColorToken(widget.ColorToken());
      model.text_style.alignment=
         ConvertLabelAlignment(widget.TextAlignment());

      const int content_width=
         model.rect.width-
         model.padding_left-
         model.padding_right;

      model.text=Ellipsize(
         widget.Text(),
         content_width,
         model.text_style.font_size,
         model.clipped
      );

      m_build_count++;
      m_last_error="";
      return true;
   }

   bool Build(CNOAT_ValueWidget &widget,
              SNOAT_ValueRenderModel &model)
   {
      if(!m_initialized || !widget.IsInitialized())
      {
         m_failed_count++;
         m_last_error="Builder or ValueWidget is not initialized";
         return false;
      }

      NOAT_ResetValueRenderModel(model);
      FillMeta(model.meta,widget,NOAT_RENDER_MODEL_VALUE);

      model.rect.x=widget.X();
      model.rect.y=widget.Y();
      model.rect.width=widget.Width();
      model.rect.height=widget.Height();

      model.padding_left=NOAT_RENDER_VALUE_PADDING_X;
      model.padding_right=NOAT_RENDER_VALUE_PADDING_X;
      model.center_y=
         model.rect.y+(model.rect.height/2)+1;

      model.label_text=widget.Label();
      model.value_text=FormatValue(widget);
      model.value_valid=widget.IsValueValid();

      model.label_style.font_name="Arial";
      model.label_style.font_size=11;
      model.label_style.foreground=
         ResolveColorToken("TEXT_MUTED");
      model.label_style.alignment=
         NOAT_RENDER_TEXT_ALIGN_LEFT;

      model.value_style.font_name="Arial";
      model.value_style.font_size=11;
      model.value_style.foreground=
         ResolveColorToken(widget.ColorToken());
      model.value_style.alignment=
         NOAT_RENDER_TEXT_ALIGN_RIGHT;

      m_build_count++;
      m_last_error="";
      return true;
   }

   bool Build(CNOAT_StatusWidget &widget,
              SNOAT_StatusRenderModel &model)
   {
      if(!m_initialized || !widget.IsInitialized())
      {
         m_failed_count++;
         m_last_error="Builder or StatusWidget is not initialized";
         return false;
      }

      NOAT_ResetStatusRenderModel(model);
      FillMeta(model.meta,widget,NOAT_RENDER_MODEL_STATUS);

      const int render_height=
         MathMin(widget.Height(),NOAT_RENDER_STATUS_HEIGHT);

      model.rect.x=widget.X();
      model.rect.y=
         widget.Y()+((widget.Height()-render_height)/2);
      model.rect.width=widget.Width();
      model.rect.height=render_height;

      model.background=
         ResolveStatusBackground(widget.Status());
      model.border=ResolveColorToken("BORDER_SOFT");

      model.icon_text=
         ResolveStatusIcon(widget.Status());
      model.status_text=widget.StatusText();
      model.message_text=widget.Message();

      model.icon_style.foreground=clrWhite;
      model.status_style.foreground=clrWhite;
      model.message_style.foreground=C'220,225,235';

      model.icon_x=model.rect.x+8;
      model.icon_y=model.rect.y+(model.rect.height/2)+1;

      model.status_x=
         model.rect.x+NOAT_RENDER_STATUS_ICON_WIDTH+8;
      model.status_y=model.rect.y+6;

      model.message_x=
         model.rect.x+NOAT_RENDER_STATUS_ICON_WIDTH+8;
      model.message_y=model.rect.y+16;

      m_build_count++;
      m_last_error="";
      return true;
   }

   bool Build(CNOAT_ProgressWidget &widget,
              SNOAT_ProgressRenderModel &model)
   {
      if(!m_initialized || !widget.IsInitialized())
      {
         m_failed_count++;
         m_last_error="Builder or ProgressWidget is not initialized";
         return false;
      }

      NOAT_ResetProgressRenderModel(model);
      FillMeta(model.meta,widget,NOAT_RENDER_MODEL_PROGRESS);

      const int bar_height=
         MathMin(widget.Height(),NOAT_RENDER_PROGRESS_BAR_HEIGHT);

      model.track_rect.x=widget.X();
      model.track_rect.y=widget.Y();
      model.track_rect.width=widget.Width();
      model.track_rect.height=bar_height;

      model.fraction=widget.Fraction();
      model.percent=widget.Percent();

      int fill_width=
         (int)MathRound(
            model.track_rect.width*model.fraction
         );

      if(fill_width<0)
         fill_width=0;

      if(fill_width>model.track_rect.width)
         fill_width=model.track_rect.width;

      model.fill_rect.x=model.track_rect.x;
      model.fill_rect.y=model.track_rect.y;
      model.fill_rect.width=fill_width;
      model.fill_rect.height=model.track_rect.height;

      model.track_background=
         ResolveColorToken("PROGRESS_TRACK");
      model.track_border=
         ResolveColorToken("BORDER_SOFT");

      model.fill_background=
         ResolveProgressFill(model.percent);
      model.fill_border=model.fill_background;

      model.show_fill=(fill_width>0);
      model.show_text=widget.ShowText();
      model.text=widget.DisplayText();

      model.text_x=
         model.track_rect.x+model.track_rect.width;
      model.text_y=
         model.track_rect.y+
         model.track_rect.height+
         NOAT_RENDER_PROGRESS_TEXT_GAP;

      m_build_count++;
      m_last_error="";
      return true;
   }

   bool IsInitialized(void){ return m_initialized; }
   ulong BuildCount(void){ return m_build_count; }
   ulong FailedCount(void){ return m_failed_count; }
   string LastError(void){ return m_last_error; }
};

#endif
