#ifndef __NOAT_DARK_THEME_MQH__
#define __NOAT_DARK_THEME_MQH__

#include "NOAT_ThemeBase.mqh"

class CNOAT_DarkTheme : public CNOAT_ThemeBase
{
public:
   virtual bool Initialize(void)
   {
      if(!CNOAT_ThemeBase::Initialize())
         return false;

      m_theme_id=NOAT_THEME_DARK;
      m_name="NOAT DARK";

      SetColor(NOAT_COLOR_CANVAS,C'12,16,22');
      SetColor(NOAT_COLOR_PANEL,C'25,30,38');
      SetColor(NOAT_COLOR_PANEL_ALT,C'32,38,48');
      SetColor(NOAT_COLOR_BORDER_SOFT,C'75,85,100');
      SetColor(NOAT_COLOR_BORDER_STRONG,C'115,125,145');

      SetColor(NOAT_COLOR_TEXT_PRIMARY,C'238,242,248');
      SetColor(NOAT_COLOR_TEXT_SECONDARY,C'194,203,215');
      SetColor(NOAT_COLOR_TEXT_MUTED,C'150,160,175');
      SetColor(NOAT_COLOR_TEXT_ACCENT,C'80,180,255');
      SetColor(NOAT_COLOR_TEXT_SUCCESS,C'80,220,130');
      SetColor(NOAT_COLOR_TEXT_WARNING,C'255,190,60');
      SetColor(NOAT_COLOR_TEXT_DANGER,C'255,90,90');

      SetColor(NOAT_COLOR_STATUS_PASS,C'25,100,60');
      SetColor(NOAT_COLOR_STATUS_WAIT,C'120,85,20');
      SetColor(NOAT_COLOR_STATUS_BLOCK,C'130,45,45');
      SetColor(NOAT_COLOR_STATUS_WARNING,C'115,75,15');
      SetColor(NOAT_COLOR_STATUS_ERROR,C'130,35,35');
      SetColor(NOAT_COLOR_STATUS_OFFLINE,C'60,65,75');

      SetColor(NOAT_COLOR_PROGRESS_TRACK,C'55,60,70');
      SetColor(NOAT_COLOR_PROGRESS_LOW,C'55,165,255');
      SetColor(NOAT_COLOR_PROGRESS_MEDIUM,C'255,190,60');
      SetColor(NOAT_COLOR_PROGRESS_HIGH,C'255,135,45');
      SetColor(NOAT_COLOR_PROGRESS_CRITICAL,C'255,90,90');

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
