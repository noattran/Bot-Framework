#ifndef __NOAT_PROGRESS_RENDER_MODEL_MQH__
#define __NOAT_PROGRESS_RENDER_MODEL_MQH__

#include "NOAT_RenderModel.mqh"

struct SNOAT_ProgressRenderModel
{
   SNOAT_RenderModelMeta meta;

   SNOAT_RenderRect track_rect;
   SNOAT_RenderRect fill_rect;

   color track_background;
   color track_border;
   color fill_background;
   color fill_border;

   bool show_fill;
   bool show_text;

   string text;
   SNOAT_RenderTextStyle text_style;
   int text_x;
   int text_y;

   double fraction;
   double percent;
};

void NOAT_ResetProgressRenderModel(SNOAT_ProgressRenderModel &model)
{
   NOAT_ResetRenderMeta(model.meta);
   model.meta.model_type=NOAT_RENDER_MODEL_PROGRESS;

   NOAT_ResetRenderRect(model.track_rect);
   NOAT_ResetRenderRect(model.fill_rect);

   model.track_background=C'55,60,70';
   model.track_border=C'75,85,100';
   model.fill_background=C'55,165,255';
   model.fill_border=C'55,165,255';

   model.show_fill=false;
   model.show_text=true;

   model.text="";
   NOAT_ResetRenderTextStyle(model.text_style);
   model.text_style.font_size=9;
   model.text_style.alignment=NOAT_RENDER_TEXT_ALIGN_RIGHT;

   model.text_x=0;
   model.text_y=0;

   model.fraction=0.0;
   model.percent=0.0;
}

#endif
