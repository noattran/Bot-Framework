#ifndef __NOAT_RENDER_PIPELINE_MQH__
#define __NOAT_RENDER_PIPELINE_MQH__
#include "../Renderer/NOAT_RendererBase.mqh"
#define NOAT_PIPELINE_MAX_WIDGETS 256
struct SNOAT_PipelineEntry{int uid;CNOAT_WidgetBase *widget;bool enabled;};
class CNOAT_RenderPipeline
{
private:
 bool m_init;CNOAT_RendererBase *m_renderer;SNOAT_PipelineEntry m_entries[];int m_rendered,m_skipped,m_failed;string m_error;
 int Find(int uid){for(int i=0;i<ArraySize(m_entries);i++)if(m_entries[i].uid==uid)return i;return -1;}
public:
 CNOAT_RenderPipeline(){m_init=false;m_renderer=NULL;m_rendered=m_skipped=m_failed=0;m_error="";}
 bool Initialize(CNOAT_RendererBase &r){if(m_init||!r.IsInitialized())return false;m_renderer=&r;ArrayResize(m_entries,0);m_init=true;return true;}
 bool Shutdown(){ArrayResize(m_entries,0);m_renderer=NULL;m_init=false;return true;}
 bool AddWidget(int uid,CNOAT_WidgetBase &w){if(!m_init||uid<0||!w.IsInitialized()||Find(uid)>=0)return false;int n=ArraySize(m_entries);if(n>=NOAT_PIPELINE_MAX_WIDGETS||ArrayResize(m_entries,n+1)!=n+1)return false;m_entries[n].uid=uid;m_entries[n].widget=&w;m_entries[n].enabled=true;return true;}
 bool Execute(){if(!m_init||m_renderer==NULL)return false;m_rendered=m_skipped=m_failed=0;for(int i=0;i<ArraySize(m_entries);i++){if(!m_entries[i].enabled||m_entries[i].widget==NULL){m_skipped++;continue;}if(!m_renderer.RenderWidget(*m_entries[i].widget)){m_failed++;continue;}if(m_renderer.LastResult()==NOAT_RENDERER_RESULT_SKIPPED)m_skipped++;else m_rendered++;}return m_failed==0;}
 int RenderedCount(){return m_rendered;}int SkippedCount(){return m_skipped;}int FailedCount(){return m_failed;}int EntryCount(){return ArraySize(m_entries);}
};
#endif
