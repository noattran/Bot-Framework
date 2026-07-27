#ifndef __NOAT_STATUS_WIDGET_MQH__
#define __NOAT_STATUS_WIDGET_MQH__

#include "NOAT_WidgetBase.mqh"

#define NOAT_STATUS_DEFAULT_FOREGROUND_TOKEN "TEXT_PRIMARY"
#define NOAT_STATUS_DEFAULT_BACKGROUND_TOKEN "BG_STATUS"
#define NOAT_STATUS_DEFAULT_ICON_TOKEN       "ICON_STATUS"
#define NOAT_STATUS_DEFAULT_ICON_SIZE        12

enum ENUM_NOAT_STATUS_CODE
{
   NOAT_STATUS_UNKNOWN=0,
   NOAT_STATUS_PASS,
   NOAT_STATUS_WAIT,
   NOAT_STATUS_BLOCK,
   NOAT_STATUS_WARNING,
   NOAT_STATUS_ERROR,
   NOAT_STATUS_OFFLINE
};

enum ENUM_NOAT_STATUS_SEVERITY
{
   NOAT_STATUS_SEVERITY_NONE=0,
   NOAT_STATUS_SEVERITY_INFO,
   NOAT_STATUS_SEVERITY_SUCCESS,
   NOAT_STATUS_SEVERITY_WARNING,
   NOAT_STATUS_SEVERITY_ERROR,
   NOAT_STATUS_SEVERITY_CRITICAL
};

enum ENUM_NOAT_STATUS_MUTATION_REASON
{
   NOAT_STATUS_MUTATION_NONE=0,
   NOAT_STATUS_MUTATION_INITIALIZED,
   NOAT_STATUS_MUTATION_SHUTDOWN,
   NOAT_STATUS_MUTATION_STATUS,
   NOAT_STATUS_MUTATION_MESSAGE,
   NOAT_STATUS_MUTATION_SEVERITY,
   NOAT_STATUS_MUTATION_FOREGROUND_TOKEN,
   NOAT_STATUS_MUTATION_BACKGROUND_TOKEN,
   NOAT_STATUS_MUTATION_ICON_TOKEN,
   NOAT_STATUS_MUTATION_ICON_SIZE
};

class CNOAT_StatusWidget : public CNOAT_WidgetBase
{
private:
   ENUM_NOAT_STATUS_CODE m_status;
   string m_message;
   ENUM_NOAT_STATUS_SEVERITY m_severity;
   string m_foreground_token;
   string m_background_token;
   string m_icon_token;
   int m_icon_size;
   ENUM_NOAT_STATUS_MUTATION_REASON m_last_status_mutation;
   string m_status_error;

   string NormalizeToken(const string value)
   {
      string result=value;
      StringTrimLeft(result);
      StringTrimRight(result);
      StringToUpper(result);
      return result;
   }

   void ClearStatusError(void) { m_status_error=""; }
   void SetStatusError(const string message) { m_status_error=message; }

   bool TouchState(const ENUM_NOAT_STATUS_MUTATION_REASON reason)
   {
      if(!MarkStateDirty())
      {
         SetStatusError(LastError());
         return false;
      }
      m_last_status_mutation=reason;
      ClearStatusError();
      return true;
   }

   bool TouchLayout(const ENUM_NOAT_STATUS_MUTATION_REASON reason)
   {
      if(!MarkLayoutDirty())
      {
         SetStatusError(LastError());
         return false;
      }
      m_last_status_mutation=reason;
      ClearStatusError();
      return true;
   }

public:
   CNOAT_StatusWidget(void)
   {
      m_status=NOAT_STATUS_UNKNOWN;
      m_message="";
      m_severity=NOAT_STATUS_SEVERITY_NONE;
      m_foreground_token=NOAT_STATUS_DEFAULT_FOREGROUND_TOKEN;
      m_background_token=NOAT_STATUS_DEFAULT_BACKGROUND_TOKEN;
      m_icon_token=NOAT_STATUS_DEFAULT_ICON_TOKEN;
      m_icon_size=NOAT_STATUS_DEFAULT_ICON_SIZE;
      m_last_status_mutation=NOAT_STATUS_MUTATION_NONE;
      m_status_error="";
   }

   virtual ~CNOAT_StatusWidget(void) { Shutdown(); }

   bool Initialize(const string widget_id,const string message="")
   {
      if(!CNOAT_WidgetBase::Initialize(widget_id,NOAT_WIDGET_TYPE_STATUS))
      {
         SetStatusError(CNOAT_WidgetBase::LastError());
         return false;
      }

      m_status=NOAT_STATUS_UNKNOWN;
      m_message=message;
      m_severity=NOAT_STATUS_SEVERITY_NONE;
      m_foreground_token=NOAT_STATUS_DEFAULT_FOREGROUND_TOKEN;
      m_background_token=NOAT_STATUS_DEFAULT_BACKGROUND_TOKEN;
      m_icon_token=NOAT_STATUS_DEFAULT_ICON_TOKEN;
      m_icon_size=NOAT_STATUS_DEFAULT_ICON_SIZE;
      m_last_status_mutation=NOAT_STATUS_MUTATION_INITIALIZED;
      ClearStatusError();
      return true;
   }

   virtual bool Shutdown(void)
   {
      m_status=NOAT_STATUS_UNKNOWN;
      m_message="";
      m_severity=NOAT_STATUS_SEVERITY_NONE;
      m_foreground_token=NOAT_STATUS_DEFAULT_FOREGROUND_TOKEN;
      m_background_token=NOAT_STATUS_DEFAULT_BACKGROUND_TOKEN;
      m_icon_token=NOAT_STATUS_DEFAULT_ICON_TOKEN;
      m_icon_size=NOAT_STATUS_DEFAULT_ICON_SIZE;
      m_last_status_mutation=NOAT_STATUS_MUTATION_SHUTDOWN;
      ClearStatusError();
      return CNOAT_WidgetBase::Shutdown();
   }

   bool SetStatus(const ENUM_NOAT_STATUS_CODE status)
   {
      if(!IsInitialized()) { SetStatusError("Status widget is not initialized"); return false; }
      if(status<NOAT_STATUS_UNKNOWN || status>NOAT_STATUS_OFFLINE)
      {
         SetStatusError("Status code is invalid");
         return false;
      }
      if(m_status==status) { ClearStatusError(); return true; }
      m_status=status;
      return TouchState(NOAT_STATUS_MUTATION_STATUS);
   }

   bool SetMessage(const string message)
   {
      if(!IsInitialized()) { SetStatusError("Status widget is not initialized"); return false; }
      if(m_message==message) { ClearStatusError(); return true; }
      m_message=message;
      return TouchState(NOAT_STATUS_MUTATION_MESSAGE);
   }

   bool SetSeverity(const ENUM_NOAT_STATUS_SEVERITY severity)
   {
      if(!IsInitialized()) { SetStatusError("Status widget is not initialized"); return false; }
      if(severity<NOAT_STATUS_SEVERITY_NONE || severity>NOAT_STATUS_SEVERITY_CRITICAL)
      {
         SetStatusError("Severity is invalid");
         return false;
      }
      if(m_severity==severity) { ClearStatusError(); return true; }
      m_severity=severity;
      return TouchState(NOAT_STATUS_MUTATION_SEVERITY);
   }

   bool SetForegroundToken(const string token)
   {
      if(!IsInitialized()) { SetStatusError("Status widget is not initialized"); return false; }
      string normalized=NormalizeToken(token);
      if(normalized=="") { SetStatusError("Foreground token is empty"); return false; }
      if(m_foreground_token==normalized) { ClearStatusError(); return true; }
      m_foreground_token=normalized;
      return TouchState(NOAT_STATUS_MUTATION_FOREGROUND_TOKEN);
   }

   bool SetBackgroundToken(const string token)
   {
      if(!IsInitialized()) { SetStatusError("Status widget is not initialized"); return false; }
      string normalized=NormalizeToken(token);
      if(normalized=="") { SetStatusError("Background token is empty"); return false; }
      if(m_background_token==normalized) { ClearStatusError(); return true; }
      m_background_token=normalized;
      return TouchState(NOAT_STATUS_MUTATION_BACKGROUND_TOKEN);
   }

   bool SetIconToken(const string token)
   {
      if(!IsInitialized()) { SetStatusError("Status widget is not initialized"); return false; }
      string normalized=NormalizeToken(token);
      if(normalized=="") { SetStatusError("Icon token is empty"); return false; }
      if(m_icon_token==normalized) { ClearStatusError(); return true; }
      m_icon_token=normalized;
      return TouchState(NOAT_STATUS_MUTATION_ICON_TOKEN);
   }

   bool SetIconSize(const int icon_size)
   {
      if(!IsInitialized()) { SetStatusError("Status widget is not initialized"); return false; }
      if(icon_size<=0) { SetStatusError("Icon size must be greater than zero"); return false; }
      if(m_icon_size==icon_size) { ClearStatusError(); return true; }
      m_icon_size=icon_size;
      return TouchLayout(NOAT_STATUS_MUTATION_ICON_SIZE);
   }

   ENUM_NOAT_STATUS_CODE Status(void) { return m_status; }
   string Message(void) { return m_message; }
   ENUM_NOAT_STATUS_SEVERITY Severity(void) { return m_severity; }
   string ForegroundToken(void) { return m_foreground_token; }
   string BackgroundToken(void) { return m_background_token; }
   string IconToken(void) { return m_icon_token; }
   int IconSize(void) { return m_icon_size; }
   ENUM_NOAT_STATUS_MUTATION_REASON LastStatusMutation(void) { return m_last_status_mutation; }
   string LastStatusError(void) { return m_status_error; }

   string StatusText(void)
   {
      switch(m_status)
      {
         case NOAT_STATUS_PASS: return "PASS";
         case NOAT_STATUS_WAIT: return "WAIT";
         case NOAT_STATUS_BLOCK: return "BLOCK";
         case NOAT_STATUS_WARNING: return "WARNING";
         case NOAT_STATUS_ERROR: return "ERROR";
         case NOAT_STATUS_OFFLINE: return "OFFLINE";
         default: return "UNKNOWN";
      }
   }

   string LastStatusMutationText(void)
   {
      switch(m_last_status_mutation)
      {
         case NOAT_STATUS_MUTATION_INITIALIZED: return "INITIALIZED";
         case NOAT_STATUS_MUTATION_SHUTDOWN: return "SHUTDOWN";
         case NOAT_STATUS_MUTATION_STATUS: return "STATUS";
         case NOAT_STATUS_MUTATION_MESSAGE: return "MESSAGE";
         case NOAT_STATUS_MUTATION_SEVERITY: return "SEVERITY";
         case NOAT_STATUS_MUTATION_FOREGROUND_TOKEN: return "FOREGROUND_TOKEN";
         case NOAT_STATUS_MUTATION_BACKGROUND_TOKEN: return "BACKGROUND_TOKEN";
         case NOAT_STATUS_MUTATION_ICON_TOKEN: return "ICON_TOKEN";
         case NOAT_STATUS_MUTATION_ICON_SIZE: return "ICON_SIZE";
         default: return "NONE";
      }
   }
};

#endif
