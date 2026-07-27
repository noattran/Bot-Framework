#ifndef __NOAT_VALUE_WIDGET_MQH__
#define __NOAT_VALUE_WIDGET_MQH__

#include "NOAT_WidgetBase.mqh"

#define NOAT_VALUE_DEFAULT_DECIMALS       2
#define NOAT_VALUE_DEFAULT_FALLBACK       "--"
#define NOAT_VALUE_DEFAULT_COLOR_TOKEN    "TEXT_PRIMARY"
#define NOAT_VALUE_MAX_DECIMALS           12

enum ENUM_NOAT_VALUE_MUTATION_REASON
{
   NOAT_VALUE_MUTATION_NONE=0,
   NOAT_VALUE_MUTATION_INITIALIZED,
   NOAT_VALUE_MUTATION_SHUTDOWN,
   NOAT_VALUE_MUTATION_LABEL,
   NOAT_VALUE_MUTATION_VALUE,
   NOAT_VALUE_MUTATION_VALIDITY,
   NOAT_VALUE_MUTATION_DECIMALS,
   NOAT_VALUE_MUTATION_PREFIX,
   NOAT_VALUE_MUTATION_SUFFIX,
   NOAT_VALUE_MUTATION_UNIT,
   NOAT_VALUE_MUTATION_NEGATIVE_SIGN,
   NOAT_VALUE_MUTATION_FALLBACK,
   NOAT_VALUE_MUTATION_COLOR_TOKEN
};

class CNOAT_ValueWidget : public CNOAT_WidgetBase
{
private:
   string m_label;
   double m_value;
   bool m_value_valid;
   int m_decimals;
   string m_prefix;
   string m_suffix;
   string m_unit;
   bool m_show_negative_sign;
   string m_fallback_text;
   string m_color_token;
   ENUM_NOAT_VALUE_MUTATION_REASON m_last_value_mutation;
   string m_value_error;

   string NormalizeColorToken(const string value)
   {
      string result=value;
      StringTrimLeft(result);
      StringTrimRight(result);
      StringToUpper(result);
      return result;
   }

   void ClearValueError(void) { m_value_error=""; }
   void SetValueError(const string message) { m_value_error=message; }

   bool TouchValueState(const ENUM_NOAT_VALUE_MUTATION_REASON reason)
   {
      if(!MarkStateDirty())
      {
         SetValueError(LastError());
         return false;
      }

      m_last_value_mutation=reason;
      ClearValueError();
      return true;
   }

   bool TouchValueLayout(const ENUM_NOAT_VALUE_MUTATION_REASON reason)
   {
      if(!MarkLayoutDirty())
      {
         SetValueError(LastError());
         return false;
      }

      m_last_value_mutation=reason;
      ClearValueError();
      return true;
   }

   string FormatNumber(void)
   {
      if(!m_value_valid)
         return m_fallback_text;

      double display_value=m_value;
      if(!m_show_negative_sign && display_value<0.0)
         display_value=MathAbs(display_value);

      return DoubleToString(display_value,m_decimals);
   }

public:
   CNOAT_ValueWidget(void)
   {
      m_label="";
      m_value=0.0;
      m_value_valid=false;
      m_decimals=NOAT_VALUE_DEFAULT_DECIMALS;
      m_prefix="";
      m_suffix="";
      m_unit="";
      m_show_negative_sign=true;
      m_fallback_text=NOAT_VALUE_DEFAULT_FALLBACK;
      m_color_token=NOAT_VALUE_DEFAULT_COLOR_TOKEN;
      m_last_value_mutation=NOAT_VALUE_MUTATION_NONE;
      m_value_error="";
   }

   virtual ~CNOAT_ValueWidget(void)
   {
      Shutdown();
   }

   bool Initialize(const string widget_id,const string label="")
   {
      if(!CNOAT_WidgetBase::Initialize(widget_id,NOAT_WIDGET_TYPE_VALUE))
      {
         SetValueError(CNOAT_WidgetBase::LastError());
         return false;
      }

      m_label=label;
      m_value=0.0;
      m_value_valid=false;
      m_decimals=NOAT_VALUE_DEFAULT_DECIMALS;
      m_prefix="";
      m_suffix="";
      m_unit="";
      m_show_negative_sign=true;
      m_fallback_text=NOAT_VALUE_DEFAULT_FALLBACK;
      m_color_token=NOAT_VALUE_DEFAULT_COLOR_TOKEN;
      m_last_value_mutation=NOAT_VALUE_MUTATION_INITIALIZED;
      ClearValueError();
      return true;
   }

   virtual bool Shutdown(void)
   {
      m_label="";
      m_value=0.0;
      m_value_valid=false;
      m_decimals=NOAT_VALUE_DEFAULT_DECIMALS;
      m_prefix="";
      m_suffix="";
      m_unit="";
      m_show_negative_sign=true;
      m_fallback_text=NOAT_VALUE_DEFAULT_FALLBACK;
      m_color_token=NOAT_VALUE_DEFAULT_COLOR_TOKEN;
      m_last_value_mutation=NOAT_VALUE_MUTATION_SHUTDOWN;
      ClearValueError();

      return CNOAT_WidgetBase::Shutdown();
   }

   bool SetLabel(const string label)
   {
      if(!IsInitialized()) { SetValueError("Value widget is not initialized"); return false; }
      if(m_label==label) { ClearValueError(); return true; }
      m_label=label;
      return TouchValueLayout(NOAT_VALUE_MUTATION_LABEL);
   }

   bool SetValue(const double value)
   {
      if(!IsInitialized()) { SetValueError("Value widget is not initialized"); return false; }
      if(!MathIsValidNumber(value)) { SetValueError("Numeric value is invalid"); return false; }
      if(m_value_valid && m_value==value) { ClearValueError(); return true; }
      m_value=value;
      m_value_valid=true;
      return TouchValueState(NOAT_VALUE_MUTATION_VALUE);
   }

   bool SetInvalid(void)
   {
      if(!IsInitialized()) { SetValueError("Value widget is not initialized"); return false; }
      if(!m_value_valid) { ClearValueError(); return true; }
      m_value_valid=false;
      return TouchValueState(NOAT_VALUE_MUTATION_VALIDITY);
   }

   bool SetDecimals(const int decimals)
   {
      if(!IsInitialized()) { SetValueError("Value widget is not initialized"); return false; }
      if(decimals<0 || decimals>NOAT_VALUE_MAX_DECIMALS)
      {
         SetValueError("Decimals are outside the supported range");
         return false;
      }
      if(m_decimals==decimals) { ClearValueError(); return true; }
      m_decimals=decimals;
      return TouchValueLayout(NOAT_VALUE_MUTATION_DECIMALS);
   }

   bool SetPrefix(const string prefix)
   {
      if(!IsInitialized()) { SetValueError("Value widget is not initialized"); return false; }
      if(m_prefix==prefix) { ClearValueError(); return true; }
      m_prefix=prefix;
      return TouchValueLayout(NOAT_VALUE_MUTATION_PREFIX);
   }

   bool SetSuffix(const string suffix)
   {
      if(!IsInitialized()) { SetValueError("Value widget is not initialized"); return false; }
      if(m_suffix==suffix) { ClearValueError(); return true; }
      m_suffix=suffix;
      return TouchValueLayout(NOAT_VALUE_MUTATION_SUFFIX);
   }

   bool SetUnit(const string unit)
   {
      if(!IsInitialized()) { SetValueError("Value widget is not initialized"); return false; }
      if(m_unit==unit) { ClearValueError(); return true; }
      m_unit=unit;
      return TouchValueLayout(NOAT_VALUE_MUTATION_UNIT);
   }

   bool SetShowNegativeSign(const bool show_negative_sign)
   {
      if(!IsInitialized()) { SetValueError("Value widget is not initialized"); return false; }
      if(m_show_negative_sign==show_negative_sign) { ClearValueError(); return true; }
      m_show_negative_sign=show_negative_sign;
      return TouchValueLayout(NOAT_VALUE_MUTATION_NEGATIVE_SIGN);
   }

   bool SetFallbackText(const string fallback_text)
   {
      if(!IsInitialized()) { SetValueError("Value widget is not initialized"); return false; }
      if(fallback_text=="") { SetValueError("Fallback text is empty"); return false; }
      if(m_fallback_text==fallback_text) { ClearValueError(); return true; }
      m_fallback_text=fallback_text;
      return TouchValueLayout(NOAT_VALUE_MUTATION_FALLBACK);
   }

   bool SetColorToken(const string color_token)
   {
      if(!IsInitialized()) { SetValueError("Value widget is not initialized"); return false; }
      const string normalized=NormalizeColorToken(color_token);
      if(normalized=="") { SetValueError("Color token is empty"); return false; }
      if(m_color_token==normalized) { ClearValueError(); return true; }
      m_color_token=normalized;
      return TouchValueState(NOAT_VALUE_MUTATION_COLOR_TOKEN);
   }

   string Label(void) { return m_label; }
   double Value(void) { return m_value; }
   bool IsValueValid(void) { return m_value_valid; }
   int Decimals(void) { return m_decimals; }
   string Prefix(void) { return m_prefix; }
   string Suffix(void) { return m_suffix; }
   string Unit(void) { return m_unit; }
   bool ShowNegativeSign(void) { return m_show_negative_sign; }
   string FallbackText(void) { return m_fallback_text; }
   string ColorToken(void) { return m_color_token; }

   string FormattedValue(void) { return FormatNumber(); }

   string DisplayText(void)
   {
      string result=m_prefix+FormatNumber()+m_suffix;
      if(m_unit!="")
         result+=" "+m_unit;
      return result;
   }

   ENUM_NOAT_VALUE_MUTATION_REASON LastValueMutation(void)
   {
      return m_last_value_mutation;
   }

   string LastValueMutationText(void)
   {
      switch(m_last_value_mutation)
      {
         case NOAT_VALUE_MUTATION_INITIALIZED:   return "INITIALIZED";
         case NOAT_VALUE_MUTATION_SHUTDOWN:      return "SHUTDOWN";
         case NOAT_VALUE_MUTATION_LABEL:         return "LABEL";
         case NOAT_VALUE_MUTATION_VALUE:         return "VALUE";
         case NOAT_VALUE_MUTATION_VALIDITY:      return "VALIDITY";
         case NOAT_VALUE_MUTATION_DECIMALS:      return "DECIMALS";
         case NOAT_VALUE_MUTATION_PREFIX:        return "PREFIX";
         case NOAT_VALUE_MUTATION_SUFFIX:        return "SUFFIX";
         case NOAT_VALUE_MUTATION_UNIT:          return "UNIT";
         case NOAT_VALUE_MUTATION_NEGATIVE_SIGN: return "NEGATIVE_SIGN";
         case NOAT_VALUE_MUTATION_FALLBACK:      return "FALLBACK";
         case NOAT_VALUE_MUTATION_COLOR_TOKEN:   return "COLOR_TOKEN";
         default:                                return "NONE";
      }
   }

   string LastValueError(void) { return m_value_error; }
};

#endif
