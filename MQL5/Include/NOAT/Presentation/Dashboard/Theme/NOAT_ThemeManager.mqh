#ifndef __NOAT_THEME_MANAGER_MQH__
#define __NOAT_THEME_MANAGER_MQH__

#include "NOAT_LightTheme.mqh"
#include "NOAT_DarkTheme.mqh"

#include "../RenderModel/NOAT_LabelRenderModel.mqh"
#include "../RenderModel/NOAT_ValueRenderModel.mqh"
#include "../RenderModel/NOAT_StatusRenderModel.mqh"
#include "../RenderModel/NOAT_ProgressRenderModel.mqh"

class CNOAT_ThemeManager
{
private:
   bool m_initialized;
   CNOAT_LightTheme m_light;
   CNOAT_DarkTheme m_dark;
   CNOAT_ThemeBase *m_active;
   ulong m_revision;
   string m_last_error;

   CNOAT_ThemeBase *ResolveTheme(const ENUM_NOAT_THEME_ID id)
   {
      if(id==NOAT_THEME_LIGHT)
         return &m_light;

      if(id==NOAT_THEME_DARK)
         return &m_dark;

      return NULL;
   }

public:
   CNOAT_ThemeManager(void)
   {
      m_initialized=false;
      m_active=NULL;
      m_revision=0;
      m_last_error="";
   }

   bool Initialize(const ENUM_NOAT_THEME_ID initial_theme=NOAT_THEME_DARK)
   {
      if(m_initialized)
      {
         m_last_error="ThemeManager is already initialized";
         return false;
      }

      if(!m_light.Initialize())
         return false;

      if(!m_dark.Initialize())
         return false;

      m_initialized=true;
      m_revision=1;

      if(!SetTheme(initial_theme))
      {
         Shutdown();
         return false;
      }

      return true;
   }

   bool Shutdown(void)
   {
      m_active=NULL;
      m_light.Shutdown();
      m_dark.Shutdown();
      m_initialized=false;
      m_revision=0;
      m_last_error="";
      return true;
   }

   bool SetTheme(const ENUM_NOAT_THEME_ID id)
   {
      if(!m_initialized)
      {
         m_last_error="ThemeManager is not initialized";
         return false;
      }

      CNOAT_ThemeBase *next=ResolveTheme(id);

      if(next==NULL)
      {
         m_last_error="Unsupported theme id";
         return false;
      }

      if(m_active==next)
         return true;

      m_active=next;
      m_revision++;
      m_last_error="";
      return true;
   }

   CNOAT_ThemeBase *ActiveTheme(void)
   {
      return m_active;
   }

   ENUM_NOAT_THEME_ID ActiveThemeId(void)
   {
      if(m_active==NULL)
         return NOAT_THEME_UNKNOWN;

      return m_active.ThemeId();
   }

   string ActiveThemeName(void)
   {
      if(m_active==NULL)
         return "";

      return m_active.Name();
   }

   color Color(const ENUM_NOAT_THEME_COLOR_TOKEN token)
   {
      if(m_active==NULL)
         return clrWhite;

      return m_active.Color(token);
   }

   SNOAT_ThemeFont Font(const ENUM_NOAT_THEME_FONT_TOKEN token)
   {
      SNOAT_ThemeFont fallback;
      fallback.family="Arial";
      fallback.size=10;
      fallback.bold=false;
      fallback.italic=false;

      if(m_active==NULL)
         return fallback;

      return m_active.Font(token);
   }

   bool Apply(SNOAT_LabelRenderModel &model)
   {
      if(m_active==NULL) return false;

      SNOAT_ThemeFont body=m_active.Font(NOAT_FONT_BODY);
      SNOAT_ThemeFont title=m_active.Font(NOAT_FONT_TITLE);

      model.text_style.font_name=
         model.text_style.bold ? title.family : body.family;

      if(model.text_style.bold)
         model.text_style.font_size=title.size;
      else
         model.text_style.font_size=body.size;

      model.text_style.foreground=
         m_active.Color(NOAT_COLOR_TEXT_PRIMARY);

      model.padding_left=m_active.Space(NOAT_SPACE_SM);
      model.padding_right=m_active.Space(NOAT_SPACE_SM);
      model.padding_top=m_active.Space(NOAT_SPACE_XS);
      model.padding_bottom=m_active.Space(NOAT_SPACE_XS);

      return true;
   }

   bool Apply(SNOAT_ValueRenderModel &model)
   {
      if(m_active==NULL) return false;

      SNOAT_ThemeFont body=m_active.Font(NOAT_FONT_BODY);

      model.label_style.font_name=body.family;
      model.label_style.font_size=body.size;
      model.label_style.foreground=
         m_active.Color(NOAT_COLOR_TEXT_MUTED);

      model.value_style.font_name=body.family;
      model.value_style.font_size=body.size;

      if(model.value_valid)
         model.value_style.foreground=
            m_active.Color(NOAT_COLOR_TEXT_SUCCESS);
      else
         model.value_style.foreground=
            m_active.Color(NOAT_COLOR_TEXT_MUTED);

      model.padding_left=m_active.Space(NOAT_SPACE_SM);
      model.padding_right=m_active.Space(NOAT_SPACE_SM);

      return true;
   }

   bool Apply(SNOAT_StatusRenderModel &model)
   {
      if(m_active==NULL) return false;

      SNOAT_ThemeFont body=m_active.Font(NOAT_FONT_BODY);
      SNOAT_ThemeFont bold=m_active.Font(NOAT_FONT_BODY_BOLD);

      model.border=m_active.Color(NOAT_COLOR_BORDER_SOFT);
      model.icon_style.font_name=body.family;
      model.icon_style.font_size=m_active.Size(NOAT_SIZE_ICON);

      model.status_style.font_name=bold.family;
      model.status_style.font_size=bold.size;
      model.status_style.bold=bold.bold;

      model.message_style.font_name=body.family;
      model.message_style.font_size=m_active.Size(NOAT_SIZE_TEXT_SMALL);
      model.message_style.foreground=
         m_active.Color(NOAT_COLOR_TEXT_SECONDARY);

      return true;
   }

   bool Apply(SNOAT_ProgressRenderModel &model)
   {
      if(m_active==NULL) return false;

      model.track_background=
         m_active.Color(NOAT_COLOR_PROGRESS_TRACK);
      model.track_border=
         m_active.Color(NOAT_COLOR_BORDER_SOFT);

      if(model.percent<60.0)
         model.fill_background=
            m_active.Color(NOAT_COLOR_PROGRESS_LOW);
      else if(model.percent<80.0)
         model.fill_background=
            m_active.Color(NOAT_COLOR_PROGRESS_MEDIUM);
      else if(model.percent<90.0)
         model.fill_background=
            m_active.Color(NOAT_COLOR_PROGRESS_HIGH);
      else
         model.fill_background=
            m_active.Color(NOAT_COLOR_PROGRESS_CRITICAL);

      model.fill_border=model.fill_background;

      SNOAT_ThemeFont body=m_active.Font(NOAT_FONT_BODY);
      model.text_style.font_name=body.family;
      model.text_style.font_size=m_active.Size(NOAT_SIZE_TEXT_SMALL);
      model.text_style.foreground=
         m_active.Color(NOAT_COLOR_TEXT_PRIMARY);

      return true;
   }

   bool IsInitialized(void){ return m_initialized; }
   ulong Revision(void){ return m_revision; }
   string LastError(void){ return m_last_error; }
};

#endif
