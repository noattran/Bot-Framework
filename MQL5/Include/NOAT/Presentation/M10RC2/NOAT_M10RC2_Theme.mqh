#ifndef __NOAT_M10RC2_THEME_MQH__
#define __NOAT_M10RC2_THEME_MQH__

#include "NOAT_M10RC2_Types.mqh"

class CNOAT_M10RC2_Theme
  {
private:
   ENUM_NOAT_M10RC2_THEME m_theme;

public:
   CNOAT_M10RC2_Theme(void) { m_theme=NOAT_M10RC2_THEME_DARK; }

   void Set(const ENUM_NOAT_M10RC2_THEME theme) { m_theme=theme; }
   ENUM_NOAT_M10RC2_THEME Get(void) const { return m_theme; }

   color Canvas(void) const { return (m_theme==NOAT_M10RC2_THEME_DARK ? C'18,22,30' : C'238,242,247'); }
   color Header(void) const { return (m_theme==NOAT_M10RC2_THEME_DARK ? C'28,35,47' : C'255,255,255'); }
   color Card(void) const { return (m_theme==NOAT_M10RC2_THEME_DARK ? C'35,43,56' : C'255,255,255'); }
   color CardAlt(void) const { return (m_theme==NOAT_M10RC2_THEME_DARK ? C'42,51,66' : C'247,249,252'); }
   color Border(void) const { return (m_theme==NOAT_M10RC2_THEME_DARK ? C'73,88,112' : C'166,177,193'); }
   color Text(void) const { return (m_theme==NOAT_M10RC2_THEME_DARK ? C'232,237,245' : C'31,38,49'); }
   color Muted(void) const { return (m_theme==NOAT_M10RC2_THEME_DARK ? C'157,170,190' : C'95,107,124'); }
   color Accent(void) const { return (m_theme==NOAT_M10RC2_THEME_DARK ? C'61,182,255' : C'0,112,210'); }
   color Positive(void) const { return C'46,204,113'; }
   color Warning(void) const { return C'245,183,45'; }
   color Negative(void) const { return C'255,99,99'; }
   color ProgressTrack(void) const { return (m_theme==NOAT_M10RC2_THEME_DARK ? C'66,76,93' : C'218,224,233'); }

   color Tone(const ENUM_NOAT_M10RC2_TONE tone) const
     {
      if(tone==NOAT_M10RC2_TONE_POSITIVE) return Positive();
      if(tone==NOAT_M10RC2_TONE_WARNING) return Warning();
      if(tone==NOAT_M10RC2_TONE_NEGATIVE) return Negative();
      if(tone==NOAT_M10RC2_TONE_ACCENT) return Accent();
      return Text();
     }
  };

#endif
