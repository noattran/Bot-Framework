#ifndef __NOAT_RENDERER_BASE_MQH__
#define __NOAT_RENDERER_BASE_MQH__

#include "../Widgets/NOAT_WidgetBase.mqh"

enum ENUM_NOAT_RENDERER_RESULT
{
   NOAT_RENDERER_RESULT_NONE=0,
   NOAT_RENDERER_RESULT_SUCCESS,
   NOAT_RENDERER_RESULT_SKIPPED,
   NOAT_RENDERER_RESULT_FAILED
};

class CNOAT_RendererBase
{
private:
   bool m_initialized;
   long m_chart_id;
   string m_object_prefix;
   ENUM_NOAT_RENDERER_RESULT m_last_result;
   string m_last_error;

public:
   CNOAT_RendererBase(void)
   {
      m_initialized=false;
      m_chart_id=0;
      m_object_prefix="NOAT";
      m_last_result=NOAT_RENDERER_RESULT_NONE;
      m_last_error="";
   }

   virtual ~CNOAT_RendererBase(void){ Shutdown(); }

   virtual bool Initialize(const long chart_id,const string object_prefix)
   {
      if(m_initialized){ m_last_error="Renderer is already initialized"; return false; }
      string p=object_prefix;
      StringTrimLeft(p); StringTrimRight(p);
      if(p==""){ m_last_error="Object prefix is empty"; return false; }
      m_chart_id=chart_id;
      m_object_prefix=p;
      m_initialized=true;
      m_last_result=NOAT_RENDERER_RESULT_NONE;
      m_last_error="";
      return true;
   }

   virtual bool Shutdown(void)
   {
      m_initialized=false;
      m_chart_id=0;
      m_object_prefix="NOAT";
      m_last_result=NOAT_RENDERER_RESULT_NONE;
      m_last_error="";
      return true;
   }

   virtual bool RenderWidget(CNOAT_WidgetBase &widget)
   {
      if(!m_initialized){ m_last_error="Renderer is not initialized"; m_last_result=NOAT_RENDERER_RESULT_FAILED; return false; }
      if(!widget.IsInitialized()){ m_last_error="Widget is not initialized"; m_last_result=NOAT_RENDERER_RESULT_FAILED; return false; }
      if(!widget.IsVisible()){ m_last_result=NOAT_RENDERER_RESULT_SKIPPED; m_last_error=""; return true; }

      // Base renderer performs contract validation only.
      m_last_result=NOAT_RENDERER_RESULT_SUCCESS;
      m_last_error="";
      return true;
   }

   bool IsInitialized(void){ return m_initialized; }
   long ChartId(void){ return m_chart_id; }
   string ObjectPrefix(void){ return m_object_prefix; }
   ENUM_NOAT_RENDERER_RESULT LastResult(void){ return m_last_result; }
   string LastError(void){ return m_last_error; }

   string BuildObjectName(CNOAT_WidgetBase &widget,const string role)
   {
      string r=role;
      StringTrimLeft(r); StringTrimRight(r); StringToUpper(r);
      return m_object_prefix+"_"+widget.Id()+"_"+r;
   }

   string LastResultText(void)
   {
      switch(m_last_result)
      {
         case NOAT_RENDERER_RESULT_SUCCESS:return "SUCCESS";
         case NOAT_RENDERER_RESULT_SKIPPED:return "SKIPPED";
         case NOAT_RENDERER_RESULT_FAILED:return "FAILED";
         default:return "NONE";
      }
   }
};

#endif
