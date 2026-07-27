#ifndef __NOAT_PROGRESS_WIDGET_MQH__
#define __NOAT_PROGRESS_WIDGET_MQH__

#include "NOAT_WidgetBase.mqh"

#define NOAT_PROGRESS_DEFAULT_MIN 0.0
#define NOAT_PROGRESS_DEFAULT_MAX 100.0
#define NOAT_PROGRESS_DEFAULT_DECIMALS 0
#define NOAT_PROGRESS_DEFAULT_FOREGROUND_TOKEN "PROGRESS_FILL"
#define NOAT_PROGRESS_DEFAULT_BACKGROUND_TOKEN "PROGRESS_TRACK"

enum ENUM_NOAT_PROGRESS_MUTATION_REASON
{
   NOAT_PROGRESS_MUTATION_NONE=0,
   NOAT_PROGRESS_MUTATION_INITIALIZED,
   NOAT_PROGRESS_MUTATION_SHUTDOWN,
   NOAT_PROGRESS_MUTATION_VALUE,
   NOAT_PROGRESS_MUTATION_RANGE,
   NOAT_PROGRESS_MUTATION_DECIMALS,
   NOAT_PROGRESS_MUTATION_SHOW_TEXT,
   NOAT_PROGRESS_MUTATION_FOREGROUND_TOKEN,
   NOAT_PROGRESS_MUTATION_BACKGROUND_TOKEN
};

class CNOAT_ProgressWidget : public CNOAT_WidgetBase
{
private:
   double m_minimum;
   double m_maximum;
   double m_value;
   int m_decimals;
   bool m_show_text;
   string m_foreground_token;
   string m_background_token;
   ENUM_NOAT_PROGRESS_MUTATION_REASON m_last_progress_mutation;
   string m_progress_error;

   string NormalizeToken(const string value)
   {
      string result=value;
      StringTrimLeft(result);
      StringTrimRight(result);
      StringToUpper(result);
      return result;
   }

   bool TouchState(const ENUM_NOAT_PROGRESS_MUTATION_REASON reason)
   {
      if(!MarkStateDirty()) { m_progress_error=LastError(); return false; }
      m_last_progress_mutation=reason;
      m_progress_error="";
      return true;
   }

   bool TouchLayout(const ENUM_NOAT_PROGRESS_MUTATION_REASON reason)
   {
      if(!MarkLayoutDirty()) { m_progress_error=LastError(); return false; }
      m_last_progress_mutation=reason;
      m_progress_error="";
      return true;
   }

public:
   CNOAT_ProgressWidget(void)
   {
      m_minimum=NOAT_PROGRESS_DEFAULT_MIN;
      m_maximum=NOAT_PROGRESS_DEFAULT_MAX;
      m_value=NOAT_PROGRESS_DEFAULT_MIN;
      m_decimals=NOAT_PROGRESS_DEFAULT_DECIMALS;
      m_show_text=true;
      m_foreground_token=NOAT_PROGRESS_DEFAULT_FOREGROUND_TOKEN;
      m_background_token=NOAT_PROGRESS_DEFAULT_BACKGROUND_TOKEN;
      m_last_progress_mutation=NOAT_PROGRESS_MUTATION_NONE;
      m_progress_error="";
   }

   virtual ~CNOAT_ProgressWidget(void){ Shutdown(); }

   bool Initialize(const string widget_id)
   {
      if(!CNOAT_WidgetBase::Initialize(widget_id,NOAT_WIDGET_TYPE_PROGRESS))
      {
         m_progress_error=CNOAT_WidgetBase::LastError();
         return false;
      }
      m_minimum=0.0; m_maximum=100.0; m_value=0.0;
      m_decimals=0; m_show_text=true;
      m_foreground_token=NOAT_PROGRESS_DEFAULT_FOREGROUND_TOKEN;
      m_background_token=NOAT_PROGRESS_DEFAULT_BACKGROUND_TOKEN;
      m_last_progress_mutation=NOAT_PROGRESS_MUTATION_INITIALIZED;
      m_progress_error="";
      return true;
   }

   virtual bool Shutdown(void)
   {
      m_last_progress_mutation=NOAT_PROGRESS_MUTATION_SHUTDOWN;
      m_progress_error="";
      return CNOAT_WidgetBase::Shutdown();
   }

   bool SetRange(const double minimum,const double maximum)
   {
      if(!IsInitialized()) { m_progress_error="Progress widget is not initialized"; return false; }
      if(!MathIsValidNumber(minimum) || !MathIsValidNumber(maximum) || maximum<=minimum)
      {
         m_progress_error="Progress range is invalid";
         return false;
      }
      if(m_minimum==minimum && m_maximum==maximum) return true;
      m_minimum=minimum; m_maximum=maximum;
      if(m_value<m_minimum) m_value=m_minimum;
      if(m_value>m_maximum) m_value=m_maximum;
      return TouchState(NOAT_PROGRESS_MUTATION_RANGE);
   }

   bool SetValue(const double value)
   {
      if(!IsInitialized()) { m_progress_error="Progress widget is not initialized"; return false; }
      if(!MathIsValidNumber(value)) { m_progress_error="Progress value is invalid"; return false; }
      double clamped=value;
      if(clamped<m_minimum) clamped=m_minimum;
      if(clamped>m_maximum) clamped=m_maximum;
      if(m_value==clamped) return true;
      m_value=clamped;
      return TouchState(NOAT_PROGRESS_MUTATION_VALUE);
   }

   bool SetDecimals(const int decimals)
   {
      if(!IsInitialized()) { m_progress_error="Progress widget is not initialized"; return false; }
      if(decimals<0 || decimals>6) { m_progress_error="Progress decimals are invalid"; return false; }
      if(m_decimals==decimals) return true;
      m_decimals=decimals;
      return TouchLayout(NOAT_PROGRESS_MUTATION_DECIMALS);
   }

   bool SetShowText(const bool show_text)
   {
      if(!IsInitialized()) { m_progress_error="Progress widget is not initialized"; return false; }
      if(m_show_text==show_text) return true;
      m_show_text=show_text;
      return TouchLayout(NOAT_PROGRESS_MUTATION_SHOW_TEXT);
   }

   bool SetForegroundToken(const string token)
   {
      if(!IsInitialized()) { m_progress_error="Progress widget is not initialized"; return false; }
      string n=NormalizeToken(token);
      if(n=="") { m_progress_error="Foreground token is empty"; return false; }
      if(m_foreground_token==n) return true;
      m_foreground_token=n;
      return TouchState(NOAT_PROGRESS_MUTATION_FOREGROUND_TOKEN);
   }

   bool SetBackgroundToken(const string token)
   {
      if(!IsInitialized()) { m_progress_error="Progress widget is not initialized"; return false; }
      string n=NormalizeToken(token);
      if(n=="") { m_progress_error="Background token is empty"; return false; }
      if(m_background_token==n) return true;
      m_background_token=n;
      return TouchState(NOAT_PROGRESS_MUTATION_BACKGROUND_TOKEN);
   }

   double Minimum(void){ return m_minimum; }
   double Maximum(void){ return m_maximum; }
   double Value(void){ return m_value; }
   double Fraction(void){ return (m_value-m_minimum)/(m_maximum-m_minimum); }
   double Percent(void){ return Fraction()*100.0; }
   int Decimals(void){ return m_decimals; }
   bool ShowText(void){ return m_show_text; }
   string ForegroundToken(void){ return m_foreground_token; }
   string BackgroundToken(void){ return m_background_token; }
   string DisplayText(void){ return DoubleToString(Percent(),m_decimals)+"%"; }
   string LastProgressError(void){ return m_progress_error; }

   string LastProgressMutationText(void)
   {
      switch(m_last_progress_mutation)
      {
         case NOAT_PROGRESS_MUTATION_INITIALIZED:return "INITIALIZED";
         case NOAT_PROGRESS_MUTATION_SHUTDOWN:return "SHUTDOWN";
         case NOAT_PROGRESS_MUTATION_VALUE:return "VALUE";
         case NOAT_PROGRESS_MUTATION_RANGE:return "RANGE";
         case NOAT_PROGRESS_MUTATION_DECIMALS:return "DECIMALS";
         case NOAT_PROGRESS_MUTATION_SHOW_TEXT:return "SHOW_TEXT";
         case NOAT_PROGRESS_MUTATION_FOREGROUND_TOKEN:return "FOREGROUND_TOKEN";
         case NOAT_PROGRESS_MUTATION_BACKGROUND_TOKEN:return "BACKGROUND_TOKEN";
         default:return "NONE";
      }
   }
};

#endif
