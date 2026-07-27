#ifndef __NOAT_THEME_BASE_MQH__
#define __NOAT_THEME_BASE_MQH__

#include "NOAT_ThemeTypes.mqh"

class CNOAT_ThemeBase
{
protected:
   bool m_initialized;
   ENUM_NOAT_THEME_ID m_theme_id;
   string m_name;

   color m_colors[NOAT_COLOR_TOKEN_COUNT];
   SNOAT_ThemeFont m_fonts[NOAT_FONT_TOKEN_COUNT];
   int m_sizes[NOAT_SIZE_TOKEN_COUNT];
   int m_spaces[NOAT_SPACE_TOKEN_COUNT];
   int m_borders[NOAT_BORDER_TOKEN_COUNT];

   ulong m_revision;
   string m_last_error;

   void SetDefaults(void)
   {
      for(int i=0;i<NOAT_COLOR_TOKEN_COUNT;i++)
         m_colors[i]=clrWhite;

      for(int i=0;i<NOAT_FONT_TOKEN_COUNT;i++)
      {
         m_fonts[i].family="Arial";
         m_fonts[i].size=10;
         m_fonts[i].bold=false;
         m_fonts[i].italic=false;
      }

      for(int i=0;i<NOAT_SIZE_TOKEN_COUNT;i++)
         m_sizes[i]=10;

      for(int i=0;i<NOAT_SPACE_TOKEN_COUNT;i++)
         m_spaces[i]=4;

      for(int i=0;i<NOAT_BORDER_TOKEN_COUNT;i++)
         m_borders[i]=0;

      m_borders[NOAT_BORDER_THIN]=1;
      m_borders[NOAT_BORDER_MEDIUM]=2;
   }

   void Touch(void)
   {
      m_revision++;
      m_last_error="";
   }

public:
   CNOAT_ThemeBase(void)
   {
      m_initialized=false;
      m_theme_id=NOAT_THEME_UNKNOWN;
      m_name="";
      m_revision=0;
      m_last_error="";
      SetDefaults();
   }

   virtual ~CNOAT_ThemeBase(void)
   {
      Shutdown();
   }

   virtual bool Initialize(void)
   {
      if(m_initialized)
      {
         m_last_error="Theme is already initialized";
         return false;
      }

      SetDefaults();
      m_initialized=true;
      m_revision=1;
      m_last_error="";
      return true;
   }

   virtual bool Shutdown(void)
   {
      m_initialized=false;
      m_theme_id=NOAT_THEME_UNKNOWN;
      m_name="";
      m_revision=0;
      m_last_error="";
      SetDefaults();
      return true;
   }

   bool SetColor(const ENUM_NOAT_THEME_COLOR_TOKEN token,const color value)
   {
      if(!m_initialized || token<0 || token>=NOAT_COLOR_TOKEN_COUNT)
      {
         m_last_error="Invalid color token";
         return false;
      }

      if(m_colors[token]==value)
         return true;

      m_colors[token]=value;
      Touch();
      return true;
   }

   bool SetFont(const ENUM_NOAT_THEME_FONT_TOKEN token,
                const string family,
                const int size,
                const bool bold=false,
                const bool italic=false)
   {
      if(!m_initialized || token<0 || token>=NOAT_FONT_TOKEN_COUNT)
      {
         m_last_error="Invalid font token";
         return false;
      }

      string normalized=family;
      StringTrimLeft(normalized);
      StringTrimRight(normalized);

      if(normalized=="" || size<=0)
      {
         m_last_error="Invalid font definition";
         return false;
      }

      m_fonts[token].family=normalized;
      m_fonts[token].size=size;
      m_fonts[token].bold=bold;
      m_fonts[token].italic=italic;
      Touch();
      return true;
   }

   bool SetSize(const ENUM_NOAT_THEME_SIZE_TOKEN token,const int value)
   {
      if(!m_initialized || token<0 || token>=NOAT_SIZE_TOKEN_COUNT || value<0)
      {
         m_last_error="Invalid size token";
         return false;
      }

      if(m_sizes[token]==value)
         return true;

      m_sizes[token]=value;
      Touch();
      return true;
   }

   bool SetSpace(const ENUM_NOAT_THEME_SPACE_TOKEN token,const int value)
   {
      if(!m_initialized || token<0 || token>=NOAT_SPACE_TOKEN_COUNT || value<0)
      {
         m_last_error="Invalid spacing token";
         return false;
      }

      if(m_spaces[token]==value)
         return true;

      m_spaces[token]=value;
      Touch();
      return true;
   }

   bool SetBorder(const ENUM_NOAT_THEME_BORDER_TOKEN token,const int value)
   {
      if(!m_initialized || token<0 || token>=NOAT_BORDER_TOKEN_COUNT || value<0)
      {
         m_last_error="Invalid border token";
         return false;
      }

      if(m_borders[token]==value)
         return true;

      m_borders[token]=value;
      Touch();
      return true;
   }

   color Color(const ENUM_NOAT_THEME_COLOR_TOKEN token)
   {
      if(token<0 || token>=NOAT_COLOR_TOKEN_COUNT)
         return clrWhite;

      return m_colors[token];
   }

   SNOAT_ThemeFont Font(const ENUM_NOAT_THEME_FONT_TOKEN token)
   {
      SNOAT_ThemeFont fallback;
      fallback.family="Arial";
      fallback.size=10;
      fallback.bold=false;
      fallback.italic=false;

      if(token<0 || token>=NOAT_FONT_TOKEN_COUNT)
         return fallback;

      return m_fonts[token];
   }

   int Size(const ENUM_NOAT_THEME_SIZE_TOKEN token)
   {
      if(token<0 || token>=NOAT_SIZE_TOKEN_COUNT)
         return 0;

      return m_sizes[token];
   }

   int Space(const ENUM_NOAT_THEME_SPACE_TOKEN token)
   {
      if(token<0 || token>=NOAT_SPACE_TOKEN_COUNT)
         return 0;

      return m_spaces[token];
   }

   int Border(const ENUM_NOAT_THEME_BORDER_TOKEN token)
   {
      if(token<0 || token>=NOAT_BORDER_TOKEN_COUNT)
         return 0;

      return m_borders[token];
   }

   bool IsInitialized(void){ return m_initialized; }
   ENUM_NOAT_THEME_ID ThemeId(void){ return m_theme_id; }
   string Name(void){ return m_name; }
   ulong Revision(void){ return m_revision; }
   string LastError(void){ return m_last_error; }
};

#endif
