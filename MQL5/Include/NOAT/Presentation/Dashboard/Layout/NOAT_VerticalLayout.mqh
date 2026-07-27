#ifndef __NOAT_VERTICAL_LAYOUT_MQH__
#define __NOAT_VERTICAL_LAYOUT_MQH__

//+------------------------------------------------------------------+
//| NOAT Framework                                                   |
//| Product Version   : 1.00                                         |
//| Module            : Dashboard / Layout                           |
//| Commit            : M08-002-006 RC1                              |
//| File              : NOAT_VerticalLayout.mqh                      |
//|                                                                  |
//| Responsibility: deterministic vertical placement algorithm.      |
//| Depends only on NOAT_LayoutBase RC2 public API.                   |
//| No Widget pointer, Chart Object, Theme or Renderer dependency.    |
//+------------------------------------------------------------------+

#include "NOAT_LayoutBase.mqh"

#define NOAT_VERTICAL_LAYOUT_EPSILON 0.0000001

class CNOAT_VerticalLayout : public CNOAT_LayoutBase
{
private:
   bool m_overflow;
   int  m_used_height;
   int  m_content_height;

   int ClampValue(const int value,
                  const int min_value,
                  const int max_value,
                  const bool max_unbounded)
   {
      int result=value;

      if(result<min_value)
         result=min_value;

      if(!max_unbounded && result>max_value)
         result=max_value;

      if(result<0)
         result=0;

      return result;
   }

   int ResolveBaseHeight(const SNOAT_LayoutItem &item)
   {
      if(item.height_policy.mode==NOAT_LAYOUT_SIZE_MODE_FIXED)
      {
         return ClampValue(item.height_policy.value,
                           item.min_height,
                           item.max_height,
                           item.max_height_unbounded);
      }

      // RC1 AUTO uses min_height as the intrinsic fallback.
      // FILL also starts from min_height before weighted expansion.
      return ClampValue(item.min_height,
                        item.min_height,
                        item.max_height,
                        item.max_height_unbounded);
   }

   int ResolveWidth(const SNOAT_LayoutItem &item,
                    const int content_width)
   {
      int result=0;

      if(item.align==NOAT_LAYOUT_ALIGN_STRETCH ||
         item.width_policy.mode==NOAT_LAYOUT_SIZE_MODE_FILL)
      {
         result=content_width;
      }
      else if(item.width_policy.mode==NOAT_LAYOUT_SIZE_MODE_FIXED)
      {
         result=item.width_policy.value;
      }
      else
      {
         // RC1 AUTO uses min_width as the intrinsic fallback.
         result=item.min_width;
      }

      result=ClampValue(result,
                        item.min_width,
                        item.max_width,
                        item.max_width_unbounded);

      if(result>content_width)
         result=content_width;

      return result;
   }

   int ResolveX(const SNOAT_LayoutItem &item,
                const int content_x,
                const int content_width,
                const int item_width)
   {
      if(item.align==NOAT_LAYOUT_ALIGN_CENTER)
         return content_x+((content_width-item_width)/2);

      if(item.align==NOAT_LAYOUT_ALIGN_END)
         return content_x+(content_width-item_width);

      return content_x;
   }

public:
   CNOAT_VerticalLayout(void)
   {
      m_overflow=false;
      m_used_height=0;
      m_content_height=0;
   }

   virtual ~CNOAT_VerticalLayout(void)
   {
      Shutdown();
   }

   bool Initialize(const string layout_id)
   {
      m_overflow=false;
      m_used_height=0;
      m_content_height=0;
      return CNOAT_LayoutBase::Initialize(layout_id,
                                          NOAT_LAYOUT_TYPE_VERTICAL);
   }

   virtual bool Shutdown(void)
   {
      m_overflow=false;
      m_used_height=0;
      m_content_height=0;
      return CNOAT_LayoutBase::Shutdown();
   }

   virtual bool Reflow(void)
   {
      if(!IsInitialized())
         return CNOAT_LayoutBase::Reflow();

      const int count=ItemCount();

      int visible_uids[];
      int planned_heights[];
      bool is_fill[];
      double fill_weights[];
      bool fill_open[];

      ArrayResize(visible_uids,count);
      ArrayResize(planned_heights,count);
      ArrayResize(is_fill,count);
      ArrayResize(fill_weights,count);
      ArrayResize(fill_open,count);

      int visible_count=0;
      int fill_count=0;
      double total_weight=0.0;
      int total_base_height=0;

      for(int i=0;i<count;i++)
      {
         const int uid=ItemUid(i);
         SNOAT_LayoutItem item;

         if(uid==NOAT_LAYOUT_ITEM_UID_NONE || !GetItem(uid,item))
            continue;

         if(!item.visible)
         {
            SetAssignedRect(uid,0,0,0,0);
            continue;
         }

         visible_uids[visible_count]=uid;
         planned_heights[visible_count]=ResolveBaseHeight(item);

         const bool fill=(item.height_policy.mode==
                          NOAT_LAYOUT_SIZE_MODE_FILL);

         is_fill[visible_count]=fill;
         fill_open[visible_count]=fill;

         double weight=item.weight;
         if(fill && weight<=NOAT_VERTICAL_LAYOUT_EPSILON)
            weight=1.0;

         fill_weights[visible_count]=weight;

         if(fill)
         {
            fill_count++;
            total_weight+=weight;
         }

         total_base_height+=planned_heights[visible_count];
         visible_count++;
      }

      ArrayResize(visible_uids,visible_count);
      ArrayResize(planned_heights,visible_count);
      ArrayResize(is_fill,visible_count);
      ArrayResize(fill_weights,visible_count);
      ArrayResize(fill_open,visible_count);

      const int content_x=X()+PaddingLeft();
      const int content_y=Y()+PaddingTop();

      int content_width=Width()-PaddingLeft()-PaddingRight();
      int content_height=Height()-PaddingTop()-PaddingBottom();

      if(content_width<0)
         content_width=0;

      if(content_height<0)
         content_height=0;

      m_content_height=content_height;

      int gap_total=0;
      if(visible_count>1)
         gap_total=Gap()*(visible_count-1);

      int extra_space=content_height-total_base_height-gap_total;

      // Weighted FILL distribution with max-height saturation.
      if(extra_space>0 && fill_count>0)
      {
         int remaining=extra_space;
         int open_count=fill_count;
         double open_weight=total_weight;

         while(remaining>0 && open_count>0 &&
               open_weight>NOAT_VERTICAL_LAYOUT_EPSILON)
         {
            bool saturated_any=false;
            int distributed_this_round=0;

            for(int i=0;i<visible_count;i++)
            {
               if(!fill_open[i])
                  continue;

               SNOAT_LayoutItem item;
               if(!GetItem(visible_uids[i],item))
                  continue;

               int share=(int)MathFloor(
                  ((double)remaining*fill_weights[i]/open_weight)+0.5
               );

               if(share<1)
                  share=1;

               int capacity=remaining;

               if(!item.max_height_unbounded)
               {
                  capacity=item.max_height-planned_heights[i];
                  if(capacity<0)
                     capacity=0;
               }

               int add=share;
               if(add>capacity)
                  add=capacity;
               if(add>remaining-distributed_this_round)
                  add=remaining-distributed_this_round;
               if(add<0)
                  add=0;

               planned_heights[i]+=add;
               distributed_this_round+=add;

               if(!item.max_height_unbounded &&
                  planned_heights[i]>=item.max_height)
               {
                  fill_open[i]=false;
                  open_count--;
                  open_weight-=fill_weights[i];
                  saturated_any=true;
               }

               if(distributed_this_round>=remaining)
                  break;
            }

            if(distributed_this_round<=0)
               break;

            remaining-=distributed_this_round;

            if(!saturated_any && remaining>0)
            {
               // Deterministic remainder distribution.
               for(int i=0;i<visible_count && remaining>0;i++)
               {
                  if(!fill_open[i])
                     continue;

                  SNOAT_LayoutItem item;
                  if(!GetItem(visible_uids[i],item))
                     continue;

                  if(!item.max_height_unbounded &&
                     planned_heights[i]>=item.max_height)
                     continue;

                  planned_heights[i]++;
                  remaining--;
               }
            }
         }
      }

      m_overflow=(total_base_height+gap_total>content_height);
      m_used_height=0;

      int cursor_y=content_y;
      int remaining_height=content_height;

      for(int i=0;i<visible_count;i++)
      {
         if(i>0)
         {
            int applied_gap=Gap();
            if(applied_gap>remaining_height)
               applied_gap=remaining_height;

            cursor_y+=applied_gap;
            remaining_height-=applied_gap;
            m_used_height+=applied_gap;
         }

         SNOAT_LayoutItem item;
         if(!GetItem(visible_uids[i],item))
            continue;

         int actual_height=planned_heights[i];
         if(actual_height>remaining_height)
         {
            actual_height=remaining_height;
            m_overflow=true;
         }

         if(actual_height<0)
            actual_height=0;

         const int item_width=ResolveWidth(item,content_width);
         const int item_x=ResolveX(item,
                                   content_x,
                                   content_width,
                                   item_width);

         if(!SetAssignedRect(visible_uids[i],
                             item_x,
                             cursor_y,
                             item_width,
                             actual_height))
         {
            return false;
         }

         cursor_y+=actual_height;
         remaining_height-=actual_height;
         m_used_height+=actual_height;
      }

      return CNOAT_LayoutBase::Reflow();
   }

   bool HasOverflow(void)
   {
      return m_overflow;
   }

   int UsedHeight(void)
   {
      return m_used_height;
   }

   int ContentHeight(void)
   {
      return m_content_height;
   }
};

#endif // __NOAT_VERTICAL_LAYOUT_MQH__
