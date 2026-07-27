#ifndef __NOAT_VALUE_RENDER_MODEL_MQH__
#define __NOAT_VALUE_RENDER_MODEL_MQH__

#include "NOAT_RenderModel.mqh"

struct SNOAT_ValueRenderModel
{
   SNOAT_RenderModelMeta meta;
   SNOAT_RenderRect rect;

   SNOAT_RenderTextStyle label_style;
   SNOAT_RenderTextStyle value_style;

   string label_text;
   string value_text;

   int padding_left;
   int padding_right;
   int center_y;

   bool value_valid;
};

void NOAT_ResetValueRenderModel(SNOAT_ValueRenderModel &model)
{
   NOAT_ResetRenderMeta(model.meta);
   model.meta.model_type=NOAT_RENDER_MODEL_VALUE;

   NOAT_ResetRenderRect(model.rect);
   NOAT_ResetRenderTextStyle(model.label_style);
   NOAT_ResetRenderTextStyle(model.value_style);

   model.label_style.foreground=C'150,160,175';
   model.value_style.alignment=NOAT_RENDER_TEXT_ALIGN_RIGHT;

   model.label_text="";
   model.value_text="";
   model.padding_left=0;
   model.padding_right=0;
   model.center_y=0;
   model.value_valid=false;
}

#endif
