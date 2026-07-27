#ifndef __NOAT_DASHBOARD_COMPOSER_MQH__
#define __NOAT_DASHBOARD_COMPOSER_MQH__
#define NOAT_COMPOSER_MAX_PAGES 8
#define NOAT_COMPOSER_MAX_SECTIONS 32
#define NOAT_COMPOSER_MAX_WIDGETS 256
struct SNOAT_ComposerPage{int uid;string name;bool visible;};
struct SNOAT_ComposerSection{int uid;int page_uid;string name;int layout_uid;bool visible;};
struct SNOAT_ComposerWidget{int uid;int section_uid;string key;int type;bool visible;};
class CNOAT_DashboardComposer
{
private:
 bool m_init;string m_id;SNOAT_ComposerPage m_pages[];SNOAT_ComposerSection m_sections[];SNOAT_ComposerWidget m_widgets[];ulong m_revision;string m_error;
 string Norm(string v){StringTrimLeft(v);StringTrimRight(v);StringToUpper(v);return v;}
 int PageIndex(int uid){for(int i=0;i<ArraySize(m_pages);i++)if(m_pages[i].uid==uid)return i;return -1;}
 int SectionIndex(int uid){for(int i=0;i<ArraySize(m_sections);i++)if(m_sections[i].uid==uid)return i;return -1;}
 int WidgetIndex(int uid){for(int i=0;i<ArraySize(m_widgets);i++)if(m_widgets[i].uid==uid)return i;return -1;}
public:
 CNOAT_DashboardComposer(){m_init=false;m_id="";m_revision=0;m_error="";}
 bool Initialize(string id){if(m_init){m_error="Already initialized";return false;}id=Norm(id);if(id==""){m_error="Empty id";return false;}m_id=id;ArrayResize(m_pages,0);ArrayResize(m_sections,0);ArrayResize(m_widgets,0);m_revision=1;m_init=true;m_error="";return true;}
 bool Shutdown(){ArrayResize(m_pages,0);ArrayResize(m_sections,0);ArrayResize(m_widgets,0);m_init=false;m_id="";m_revision=0;m_error="";return true;}
 bool AddPage(int uid,string name){if(!m_init||uid<0||PageIndex(uid)>=0||ArraySize(m_pages)>=NOAT_COMPOSER_MAX_PAGES)return false;name=Norm(name);if(name=="")return false;int n=ArraySize(m_pages);if(ArrayResize(m_pages,n+1)!=n+1)return false;m_pages[n].uid=uid;m_pages[n].name=name;m_pages[n].visible=true;m_revision++;return true;}
 bool AddSection(int uid,int page_uid,string name,int layout_uid){if(!m_init||uid<0||layout_uid<0||PageIndex(page_uid)<0||SectionIndex(uid)>=0||ArraySize(m_sections)>=NOAT_COMPOSER_MAX_SECTIONS)return false;name=Norm(name);if(name=="")return false;int n=ArraySize(m_sections);if(ArrayResize(m_sections,n+1)!=n+1)return false;m_sections[n].uid=uid;m_sections[n].page_uid=page_uid;m_sections[n].name=name;m_sections[n].layout_uid=layout_uid;m_sections[n].visible=true;m_revision++;return true;}
 bool AddWidget(int uid,int section_uid,string key,int type){if(!m_init||uid<0||SectionIndex(section_uid)<0||WidgetIndex(uid)>=0||ArraySize(m_widgets)>=NOAT_COMPOSER_MAX_WIDGETS)return false;key=Norm(key);if(key=="")return false;int n=ArraySize(m_widgets);if(ArrayResize(m_widgets,n+1)!=n+1)return false;m_widgets[n].uid=uid;m_widgets[n].section_uid=section_uid;m_widgets[n].key=key;m_widgets[n].type=type;m_widgets[n].visible=true;m_revision++;return true;}
 bool SetPageVisible(int uid,bool v){int i=PageIndex(uid);if(i<0)return false;if(m_pages[i].visible==v)return true;m_pages[i].visible=v;m_revision++;return true;}
 int PageCount(){return ArraySize(m_pages);}int SectionCount(){return ArraySize(m_sections);}int WidgetCount(){return ArraySize(m_widgets);}ulong Revision(){return m_revision;}string LastError(){return m_error;}
};
#endif
