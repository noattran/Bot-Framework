#ifndef __NOAT_STATUS_RENDER_MODEL_MQH__
#define __NOAT_STATUS_RENDER_MODEL_MQH__

#include "NOAT_RenderModel.mqh"

struct SNOAT_StatusRenderModel
{
   SNOAT_RenderModelMeta meta;
   SNOAT_RenderRect rect;

   color background;
   color border;

   string icon_text;
   SNOAT_RenderTextStyle icon_style;

   string status_text;
   SNOAT_RenderTextStyle status_style;

   string message_text;
   SNOAT_RenderTextStyle message_style;

   int icon_x;
   int icon_y;
   int status_x;
   int status_y;
   int message_x;
   int message_y;
};

void NOAT_ResetStatusRenderModel(SNOAT_StatusRenderModel &model)
{
   NOAT_ResetRenderMeta(model.meta);
   model.meta.model_type=NOAT_RENDER_MODEL_STATUS;

   NOAT_ResetRenderRect(model.rect);

   model.background=C'45,50,60';
   model.border=C'75,85,100';

   model.icon_text="?";
   NOAT_ResetRenderTextStyle(model.icon_style);
   model.icon_style.font_size=9;

   model.status_text="UNKNOWN";
   NOAT_ResetRenderTextStyle(model.status_style);
   model.status_style.font_size=9;
   model.status_style.bold=true;

   model.message_text="";
   NOAT_ResetRenderTextStyle(model.message_style);
   model.message_style.font_size=8;
   model.message_style.foreground=C'220,225,235';

   model.icon_x=0;
   model.icon_y=0;
   model.status_x=0;
   model.status_y=0;
   model.message_x=0;
   model.message_y=0;
}

#endif
