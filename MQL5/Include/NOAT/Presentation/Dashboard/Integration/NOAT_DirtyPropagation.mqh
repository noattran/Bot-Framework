#ifndef __NOAT_DIRTY_PROPAGATION_MQH__
#define __NOAT_DIRTY_PROPAGATION_MQH__
#define NOAT_DIRTY_PARENT_NONE -1
enum ENUM_NOAT_DIRTY_LEVEL{NOAT_DIRTY_LEVEL_CLEAN=0,NOAT_DIRTY_LEVEL_STATE,NOAT_DIRTY_LEVEL_LAYOUT};
struct SNOAT_DirtyNode{int uid;int parent_uid;ENUM_NOAT_DIRTY_LEVEL level;};
class CNOAT_DirtyPropagation
{
private:
 bool m_init;SNOAT_DirtyNode m_nodes[];ulong m_revision;
 int Find(int uid){for(int i=0;i<ArraySize(m_nodes);i++)if(m_nodes[i].uid==uid)return i;return -1;}
public:
 CNOAT_DirtyPropagation(){m_init=false;m_revision=0;}
 bool Initialize(){if(m_init)return false;ArrayResize(m_nodes,0);m_revision=1;m_init=true;return true;}
 bool Shutdown(){ArrayResize(m_nodes,0);m_revision=0;m_init=false;return true;}
 bool AddNode(int uid,int parent=NOAT_DIRTY_PARENT_NONE){if(!m_init||uid<0||Find(uid)>=0||(parent!=NOAT_DIRTY_PARENT_NONE&&Find(parent)<0))return false;int n=ArraySize(m_nodes);if(ArrayResize(m_nodes,n+1)!=n+1)return false;m_nodes[n].uid=uid;m_nodes[n].parent_uid=parent;m_nodes[n].level=NOAT_DIRTY_LEVEL_CLEAN;m_revision++;return true;}
 bool MarkDirty(int uid,ENUM_NOAT_DIRTY_LEVEL level){if(level==NOAT_DIRTY_LEVEL_CLEAN)return false;int current=uid;while(current!=NOAT_DIRTY_PARENT_NONE){int i=Find(current);if(i<0)return false;if(m_nodes[i].level<level)m_nodes[i].level=level;current=m_nodes[i].parent_uid;}m_revision++;return true;}
 bool ClearNode(int uid,bool recursive=false){int i=Find(uid);if(i<0)return false;m_nodes[i].level=NOAT_DIRTY_LEVEL_CLEAN;if(recursive){for(int n=0;n<ArraySize(m_nodes);n++){int p=m_nodes[n].parent_uid;while(p!=NOAT_DIRTY_PARENT_NONE){if(p==uid){m_nodes[n].level=NOAT_DIRTY_LEVEL_CLEAN;break;}int pi=Find(p);if(pi<0)break;p=m_nodes[pi].parent_uid;}}}m_revision++;return true;}
 ENUM_NOAT_DIRTY_LEVEL Level(int uid){int i=Find(uid);return i<0?NOAT_DIRTY_LEVEL_CLEAN:m_nodes[i].level;}ulong Revision(){return m_revision;}
};
#endif
