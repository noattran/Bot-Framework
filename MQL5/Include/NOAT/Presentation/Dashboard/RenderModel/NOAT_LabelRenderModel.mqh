#ifndef __NOAT_LABEL_RENDER_MODEL_MQH__
#define __NOAT_LABEL_RENDER_MODEL_MQH__

#include "NOAT_RenderModel.mqh"

struct SNOAT_LabelRenderModel
{
   SNOAT_RenderModelMeta meta;
   SNOAT_RenderRect rect;
   SNOAT_RenderTextStyle text_style;

   string text;
   int padding_left;
   int padding_top;
   int padding_right;
   int padding_bottom;
   bool clipped;
};

void NOAT_ResetLabelRenderModel(SNOAT_LabelRenderModel &model)
{
   NOAT_ResetRenderMeta(model.meta);
   model.meta.model_type=NOAT_RENDER_MODEL_LABEL;

   NOAT_ResetRenderRect(model.rect);
   NOAT_ResetRenderTextStyle(model.text_style);

   model.text="";
   model.padding_left=0;
   model.padding_top=0;
   model.padding_right=0;
   model.padding_bottom=0;
   model.clipped=false;
}

#endif
