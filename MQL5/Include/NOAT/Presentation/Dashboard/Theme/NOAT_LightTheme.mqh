#ifndef __NOAT_LIGHT_THEME_MQH__
#define __NOAT_LIGHT_THEME_MQH__

#include "NOAT_ThemeBase.mqh"

class CNOAT_LightTheme : public CNOAT_ThemeBase
{
public:
   virtual bool Initialize(void)
   {
      if(!CNOAT_ThemeBase::Initialize())
         return false;

      m_theme_id=NOAT_THEME_LIGHT;
      m_name="NOAT LIGHT";

      SetColor(NOAT_COLOR_CANVAS,C'238,242,247');
      SetColor(NOAT_COLOR_PANEL,C'255,255,255');
      SetColor(NOAT_COLOR_PANEL_ALT,C'246,248,251');
      SetColor(NOAT_COLOR_BORDER_SOFT,C'205,213,224');
      SetColor(NOAT_COLOR_BORDER_STRONG,C'160,172,188');

      SetColor(NOAT_COLOR_TEXT_PRIMARY,C'28,36,48');
      SetColor(NOAT_COLOR_TEXT_SECONDARY,C'66,78,96');
      SetColor(NOAT_COLOR_TEXT_MUTED,C'120,132,148');
      SetColor(NOAT_COLOR_TEXT_ACCENT,C'0,112,192');
      SetColor(NOAT_COLOR_TEXT_SUCCESS,C'22,145,84');
      SetColor(NOAT_COLOR_TEXT_WARNING,C'190,118,0');
      SetColor(NOAT_COLOR_TEXT_DANGER,C'196,45,52');

      SetColor(NOAT_COLOR_STATUS_PASS,C'33,156,91');
      SetColor(NOAT_COLOR_STATUS_WAIT,C'207,139,16');
      SetColor(NOAT_COLOR_STATUS_BLOCK,C'190,55,62');
      SetColor(NOAT_COLOR_STATUS_WARNING,C'218,142,20');
      SetColor(NOAT_COLOR_STATUS_ERROR,C'190,45,52');
      SetColor(NOAT_COLOR_STATUS_OFFLINE,C'112,122,136');

      SetColor(NOAT_COLOR_PROGRESS_TRACK,C'220,226,234');
      SetColor(NOAT_COLOR_PROGRESS_LOW,C'35,145,225');
      SetColor(NOAT_COLOR_PROGRESS_MEDIUM,C'224,159,31');
      SetColor(NOAT_COLOR_PROGRESS_HIGH,C'232,112,32');
      SetColor(NOAT_COLOR_PROGRESS_CRITICAL,C'205,49,55');

      SetFont(NOAT_FONT_BODY,"Arial",10,false,false);
      SetFont(NOAT_FONT_BODY_BOLD,"Arial",10,true,false);
      SetFont(NOAT_FONT_TITLE,"Arial",14,true,false);
      SetFont(NOAT_FONT_MONO,"Consolas",9,false,false);

      SetSize(NOAT_SIZE_TEXT_SMALL,8);
      SetSize(NOAT_SIZE_TEXT_BODY,10);
      SetSize(NOAT_SIZE_TEXT_TITLE,14);
      SetSize(NOAT_SIZE_ICON,10);
      SetSize(NOAT_SIZE_STATUS_HEIGHT,22);
      SetSize(NOAT_SIZE_PROGRESS_HEIGHT,12);

      SetSpace(NOAT_SPACE_XS,2);
      SetSpace(NOAT_SPACE_SM,4);
      SetSpace(NOAT_SPACE_MD,8);
      SetSpace(NOAT_SPACE_LG,12);
      SetSpace(NOAT_SPACE_XL,16);

      SetBorder(NOAT_BORDER_NONE,0);
      SetBorder(NOAT_BORDER_THIN,1);
      SetBorder(NOAT_BORDER_MEDIUM,2);

      return true;
   }
};

#endif
