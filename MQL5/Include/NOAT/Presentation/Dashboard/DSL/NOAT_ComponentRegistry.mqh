#ifndef __NOAT_COMPONENT_REGISTRY_MQH__
#define __NOAT_COMPONENT_REGISTRY_MQH__

#include "../Components/NOAT_ComponentBase.mqh"

#define NOAT_COMPONENT_REGISTRY_MAX 256

struct SNOAT_ComponentRegistryEntry
{
   int uid;
   string id;
   ENUM_NOAT_COMPONENT_TYPE type;
   CNOAT_ComponentBase *component;
};

class CNOAT_ComponentRegistry
{
private:
   bool m_initialized;
   SNOAT_ComponentRegistryEntry m_entries[];
   ulong m_revision;
   string m_last_error;

   int FindByUid(const int uid)
   {
      for(int i=0;i<ArraySize(m_entries);i++)
         if(m_entries[i].uid==uid)
            return i;
      return -1;
   }

   int FindById(const string id)
   {
      for(int i=0;i<ArraySize(m_entries);i++)
         if(m_entries[i].id==id)
            return i;
      return -1;
   }

public:
   CNOAT_ComponentRegistry(void)
   {
      m_initialized=false;
      ArrayResize(m_entries,0);
      m_revision=0;
      m_last_error="";
   }

   bool Initialize(void)
   {
      if(m_initialized)
         return false;

      ArrayResize(m_entries,0);
      m_initialized=true;
      m_revision=1;
      m_last_error="";
      return true;
   }

   bool Shutdown(void)
   {
      ArrayResize(m_entries,0);
      m_initialized=false;
      m_revision=0;
      m_last_error="";
      return true;
   }

   bool Register(const int uid,CNOAT_ComponentBase &component)
   {
      if(!m_initialized || !component.IsInitialized())
      {
         m_last_error="Registry or component is not initialized";
         return false;
      }

      if(uid<0 || FindByUid(uid)>=0 || FindById(component.Id())>=0)
      {
         m_last_error="Duplicate/invalid component registration";
         return false;
      }

      const int count=ArraySize(m_entries);
      if(count>=NOAT_COMPONENT_REGISTRY_MAX ||
         ArrayResize(m_entries,count+1)!=(count+1))
      {
         m_last_error="Cannot allocate registry entry";
         return false;
      }

      m_entries[count].uid=uid;
      m_entries[count].id=component.Id();
      m_entries[count].type=component.Type();
      m_entries[count].component=GetPointer(component);

      m_revision++;
      m_last_error="";
      return true;
   }

   CNOAT_ComponentBase *Find(const int uid)
   {
      const int index=FindByUid(uid);
      if(index<0)
         return NULL;

      return m_entries[index].component;
   }

   CNOAT_ComponentBase *Find(const string id)
   {
      const int index=FindById(id);
      if(index<0)
         return NULL;

      return m_entries[index].component;
   }

   bool ApplyRect(const int uid,const int x,const int y,const int width,const int height)
   {
      CNOAT_ComponentBase *component=Find(uid);
      if(component==NULL)
      {
         m_last_error="Component not found";
         return false;
      }

      if(!component.SetRect(x,y,width,height))
      {
         m_last_error=component.LastError();
         return false;
      }

      m_revision++;
      return true;
   }

   int Count(void){ return ArraySize(m_entries); }
   ulong Revision(void){ return m_revision; }
   string LastError(void){ return m_last_error; }
};

#endif
