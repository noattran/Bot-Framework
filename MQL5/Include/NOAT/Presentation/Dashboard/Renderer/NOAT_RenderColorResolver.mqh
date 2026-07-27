#ifndef __NOAT_RENDER_COLOR_RESOLVER_RC2_MQH__
#define __NOAT_RENDER_COLOR_RESOLVER_RC2_MQH__

color NOAT_ResolveColorToken(string token)
{
   StringToUpper(token);

   if(token=="TEXT_PRIMARY") return clrWhite;
   if(token=="TEXT_ACCENT") return C'80,180,255';
   if(token=="TEXT_SUCCESS") return C'80,220,130';
   if(token=="TEXT_WARNING") return C'255,190,60';
   if(token=="TEXT_DANGER") return C'255,90,90';
   if(token=="TEXT_MUTED") return C'150,160,175';

   if(token=="BG_STATUS") return C'45,50,60';
   if(token=="BG_PASS") return C'25,100,60';
   if(token=="BG_WAIT") return C'120,85,20';
   if(token=="BG_BLOCK") return C'130,45,45';
   if(token=="BG_WARNING") return C'115,75,15';
   if(token=="BG_ERROR") return C'130,35,35';
   if(token=="BG_OFFLINE") return C'60,65,75';

   if(token=="PROGRESS_LOW") return C'55,165,255';
   if(token=="PROGRESS_MEDIUM") return C'255,190,60';
   if(token=="PROGRESS_HIGH") return C'255,135,45';
   if(token=="PROGRESS_CRITICAL") return C'255,90,90';
   if(token=="PROGRESS_TRACK") return C'55,60,70';

   if(token=="BORDER_SOFT") return C'75,85,100';
   if(token=="BORDER_STRONG") return C'115,125,145';

   return clrWhite;
}

#endif
