#ifndef __NOAT_WIDGET_TYPES_MQH__
#define __NOAT_WIDGET_TYPES_MQH__

#define NOAT_WIDGET_MAX_ITEMS 48

enum ENUM_NOAT_WIDGET_TYPE
  {
   NOAT_WIDGET_LABEL=0,
   NOAT_WIDGET_VALUE=1,
   NOAT_WIDGET_STATUS=2,
   NOAT_WIDGET_SECTION=3,
   NOAT_WIDGET_SEPARATOR=4
  };

struct NOAT_WidgetStyle
  {
   color text_color;
   color value_color;
   color background_color;
   color border_color;
   int   font_size;
   bool  bold;

   void Reset()
     {
      text_color=clrWhite;
      value_color=clrWhite;
      background_color=clrNONE;
      border_color=clrNONE;
      font_size=10;
      bold=false;
     }
  };

struct NOAT_WidgetModel
  {
   string                key;
   ENUM_NOAT_WIDGET_TYPE type;
   string                label;
   string                value;
   bool                  visible;
   int                   preferred_height;
   NOAT_WidgetStyle      style;

   void Reset()
     {
      key="";
      type=NOAT_WIDGET_LABEL;
      label="";
      value="";
      visible=true;
      preferred_height=24;
      style.Reset();
     }
  };

struct NOAT_WidgetRenderStats
  {
   ulong render_calls;
   ulong objects_created;
   ulong objects_updated;
   ulong objects_hidden;
   int   visible_widgets;

   void Reset()
     {
      render_calls=0;
      objects_created=0;
      objects_updated=0;
      objects_hidden=0;
      visible_widgets=0;
     }
  };

#endif
