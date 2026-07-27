#ifndef __NOAT_M10RC2_AUTOLAYOUT_MQH__
#define __NOAT_M10RC2_AUTOLAYOUT_MQH__

#include "NOAT_M10RC2_Types.mqh"
#include "NOAT_M10RC2_DSL.mqh"

class CNOAT_M10RC2_AutoLayout
  {
private:
   long m_revision;

public:
   CNOAT_M10RC2_AutoLayout(void) { m_revision=0; }
   long Revision(void) const { return m_revision; }

   int Build(const CNOAT_M10RC2_DashboardBuilder &builder,
             SNOAT_M10RC2_RenderNode &nodes[],
             const int origin_x,const int origin_y,
             const int width,const int height)
     {
      int count=MathMin(builder.Count(),ArraySize(nodes));
      int gap=10;
      int pad=14;
      int header_h=54;
      int footer_h=34;
      int content_y=origin_y+header_h+gap;
      int content_h=height-header_h-footer_h-gap*2;
      int columns=2;
      int card_w=(width-pad*2-gap)/columns;
      int rows=(int)MathCeil((double)MathMax(1,count-1)/(double)columns);
      int card_h=(rows>0 ? MathMax(64,(content_h-gap*(rows-1))/rows) : 70);

      for(int i=0;i<count;i++)
        {
         SNOAT_M10RC2_Component c;
         builder.Get(i,c);
         nodes[i].id=c.id;
         nodes[i].type=c.type;
         nodes[i].caption=c.caption;
         nodes[i].value=c.value;
         nodes[i].detail=c.detail;
         nodes[i].progress=c.progress;
         nodes[i].tone=c.tone;
         nodes[i].visible=c.visible;

         if(i==0 && c.type==NOAT_M10RC2_COMPONENT_TITLE)
           {
            nodes[i].x=origin_x+1;
            nodes[i].y=origin_y+1;
            nodes[i].w=width-2;
            nodes[i].h=header_h-2;
           }
         else
           {
            int k=i-1;
            int col=k%columns;
            int row=k/columns;
            nodes[i].x=origin_x+pad+col*(card_w+gap);
            nodes[i].y=content_y+row*(card_h+gap);
            nodes[i].w=card_w;
            nodes[i].h=card_h;
           }
        }

      m_revision++;
      return count;
     }
  };

#endif
