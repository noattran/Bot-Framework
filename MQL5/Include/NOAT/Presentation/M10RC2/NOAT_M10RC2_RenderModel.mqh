#ifndef __NOAT_M10RC2_RENDERMODEL_MQH__
#define __NOAT_M10RC2_RENDERMODEL_MQH__

#include "NOAT_M10RC2_Types.mqh"

class CNOAT_M10RC2_RenderModel
  {
private:
   SNOAT_M10RC2_RenderNode m_nodes[NOAT_M10RC2_MAX_NODES];
   int m_count;
   long m_revision;

public:
   CNOAT_M10RC2_RenderModel(void) { m_count=0; m_revision=0; }

   void Set(SNOAT_M10RC2_RenderNode &nodes[],const int count)
     {
      m_count=MathMin(count,NOAT_M10RC2_MAX_NODES);
      for(int i=0;i<m_count;i++) m_nodes[i]=nodes[i];
      m_revision++;
     }

   int Count(void) const { return m_count; }
   long Revision(void) const { return m_revision; }

   bool Get(const int index,SNOAT_M10RC2_RenderNode &out) const
     {
      if(index<0 || index>=m_count) return false;
      out=m_nodes[index];
      return true;
     }
  };

#endif
