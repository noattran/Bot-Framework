#ifndef __NOAT_RENDER_MODEL_MQH__
#define __NOAT_RENDER_MODEL_MQH__

//+------------------------------------------------------------------+
//| NOAT Framework                                                   |
//| Product Version : 1.00                                           |
//| Commit          : M08-004-006 RC1                                |
//| Module          : Dashboard / RenderModel                        |
//|                                                                  |
//| Immutable-by-convention rendering data.                           |
//| Renderers consume these models and do not read Widget state.      |
//+------------------------------------------------------------------+

enum ENUM_NOAT_RENDER_MODEL_TYPE
{
   NOAT_RENDER_MODEL_UNKNOWN=0,
   NOAT_RENDER_MODEL_LABEL,
   NOAT_RENDER_MODEL_VALUE,
   NOAT_RENDER_MODEL_STATUS,
   NOAT_RENDER_MODEL_PROGRESS
};

enum ENUM_NOAT_RENDER_TEXT_ALIGN
{
   NOAT_RENDER_TEXT_ALIGN_LEFT=0,
   NOAT_RENDER_TEXT_ALIGN_CENTER,
   NOAT_RENDER_TEXT_ALIGN_RIGHT
};

struct SNOAT_RenderRect
{
   int x;
   int y;
   int width;
   int height;
};

struct SNOAT_RenderTextStyle
{
   string font_name;
   int font_size;
   bool bold;
   bool italic;
   color foreground;
   ENUM_NOAT_RENDER_TEXT_ALIGN alignment;
};

struct SNOAT_RenderModelMeta
{
   string model_id;
   ENUM_NOAT_RENDER_MODEL_TYPE model_type;
   bool visible;
   bool enabled;
   ulong source_revision;
};

void NOAT_ResetRenderRect(SNOAT_RenderRect &rect)
{
   rect.x=0;
   rect.y=0;
   rect.width=0;
   rect.height=0;
}

void NOAT_ResetRenderTextStyle(SNOAT_RenderTextStyle &style)
{
   style.font_name="Arial";
   style.font_size=10;
   style.bold=false;
   style.italic=false;
   style.foreground=clrWhite;
   style.alignment=NOAT_RENDER_TEXT_ALIGN_LEFT;
}

void NOAT_ResetRenderMeta(SNOAT_RenderModelMeta &meta)
{
   meta.model_id="";
   meta.model_type=NOAT_RENDER_MODEL_UNKNOWN;
   meta.visible=true;
   meta.enabled=true;
   meta.source_revision=0;
}

#endif
