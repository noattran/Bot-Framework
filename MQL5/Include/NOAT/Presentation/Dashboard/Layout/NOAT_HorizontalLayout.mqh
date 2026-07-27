#ifndef __NOAT_HORIZONTAL_LAYOUT_MQH__
#define __NOAT_HORIZONTAL_LAYOUT_MQH__

//+------------------------------------------------------------------+
//| NOAT Framework                                                   |
//| Product Version   : 1.00                                         |
//| Module            : Dashboard / Layout                           |
//| Commit            : M08-002-007 RC1                              |
//| File              : NOAT_HorizontalLayout.mqh                    |
//|                                                                  |
//| Responsibility: deterministic horizontal placement algorithm.    |
//| Depends only on NOAT_LayoutBase RC2 public API.                   |
//| No Widget pointer, Chart Object, Theme or Renderer dependency.    |
//+------------------------------------------------------------------+

#include "NOAT_LayoutBase.mqh"

#define NOAT_HORIZONTAL_LAYOUT_EPSILON 0.0000001

class CNOAT_HorizontalLayout : public CNOAT_LayoutBase
{
private:
   bool m_overflow;
   int  m_used_width;
   int  m_content_width;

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

   int ResolveBaseWidth(const SNOAT_LayoutItem &item)
   {
      if(item.width_policy.mode==NOAT_LAYOUT_SIZE_MODE_FIXED)
      {
         return ClampValue(item.width_policy.value,
                           item.min_width,
                           item.max_width,
                           item.max_width_unbounded);
      }

      // RC1 AUTO uses min_width as intrinsic fallback.
      // FILL starts from min_width before weighted expansion.
      return ClampValue(item.min_width,
                        item.min_width,
                        item.max_width,
                        item.max_width_unbounded);
   }

   int ResolveHeight(const SNOAT_LayoutItem &item,
                     const int content_height)
   {
      int result=0;

      if(item.align==NOAT_LAYOUT_ALIGN_STRETCH ||
         item.height_policy.mode==NOAT_LAYOUT_SIZE_MODE_FILL)
      {
         result=content_height;
      }
      else if(item.height_policy.mode==NOAT_LAYOUT_SIZE_MODE_FIXED)
      {
         result=item.height_policy.value;
      }
      else
      {
         // RC1 AUTO uses min_height as intrinsic fallback.
         result=item.min_height;
      }

      result=ClampValue(result,
                        item.min_height,
                        item.max_height,
                        item.max_height_unbounded);

      if(result>content_height)
         result=content_height;

      return result;
   }

   int ResolveY(const SNOAT_LayoutItem &item,
                const int content_y,
                const int content_height,
                const int item_height)
   {
      if(item.align==NOAT_LAYOUT_ALIGN_CENTER)
         return content_y+((content_height-item_height)/2);

      if(item.align==NOAT_LAYOUT_ALIGN_END)
         return content_y+(content_height-item_height);

      return content_y;
   }

public:
   CNOAT_HorizontalLayout(void)
   {
      m_overflow=false;
      m_used_width=0;
      m_content_width=0;
   }

   virtual ~CNOAT_HorizontalLayout(void)
   {
      Shutdown();
   }

   bool Initialize(const string layout_id)
   {
      m_overflow=false;
      m_used_width=0;
      m_content_width=0;

      return CNOAT_LayoutBase::Initialize(layout_id,
                                          NOAT_LAYOUT_TYPE_HORIZONTAL);
   }

   virtual bool Shutdown(void)
   {
      m_overflow=false;
      m_used_width=0;
      m_content_width=0;

      return CNOAT_LayoutBase::Shutdown();
   }

   virtual bool Reflow(void)
   {
      if(!IsInitialized())
         return CNOAT_LayoutBase::Reflow();

      const int count=ItemCount();

      int visible_uids[];
      int planned_widths[];
      bool fill_open[];
      double fill_weights[];

      ArrayResize(visible_uids,count);
      ArrayResize(planned_widths,count);
      ArrayResize(fill_open,count);
      ArrayResize(fill_weights,count);

      int visible_count=0;
      int fill_count=0;
      int total_base_width=0;
      double total_weight=0.0;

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
         planned_widths[visible_count]=ResolveBaseWidth(item);

         const bool is_fill=
            (item.width_policy.mode==NOAT_LAYOUT_SIZE_MODE_FILL);

         fill_open[visible_count]=is_fill;

         double weight=item.weight;
         if(is_fill && weight<=NOAT_HORIZONTAL_LAYOUT_EPSILON)
            weight=1.0;

         fill_weights[visible_count]=weight;

         if(is_fill)
         {
            fill_count++;
            total_weight+=weight;
         }

         total_base_width+=planned_widths[visible_count];
         visible_count++;
      }

      ArrayResize(visible_uids,visible_count);
      ArrayResize(planned_widths,visible_count);
      ArrayResize(fill_open,visible_count);
      ArrayResize(fill_weights,visible_count);

      const int content_x=X()+PaddingLeft();
      const int content_y=Y()+PaddingTop();

      int content_width=Width()-PaddingLeft()-PaddingRight();
      int content_height=Height()-PaddingTop()-PaddingBottom();

      if(content_width<0)
         content_width=0;

      if(content_height<0)
         content_height=0;

      m_content_width=content_width;

      int gap_total=0;
      if(visible_count>1)
         gap_total=Gap()*(visible_count-1);

      int extra_space=content_width-total_base_width-gap_total;

      // Weighted FILL distribution with max-width saturation.
      if(extra_space>0 && fill_count>0)
      {
         int remaining=extra_space;
         int open_count=fill_count;
         double open_weight=total_weight;

         while(remaining>0 && open_count>0 &&
               open_weight>NOAT_HORIZONTAL_LAYOUT_EPSILON)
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

               if(!item.max_width_unbounded)
               {
                  capacity=item.max_width-planned_widths[i];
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

               planned_widths[i]+=add;
               distributed_this_round+=add;

               if(!item.max_width_unbounded &&
                  planned_widths[i]>=item.max_width)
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

                  if(!item.max_width_unbounded &&
                     planned_widths[i]>=item.max_width)
                     continue;

                  planned_widths[i]++;
                  remaining--;
               }
            }
         }
      }

      m_overflow=(total_base_width+gap_total>content_width);
      m_used_width=0;

      int cursor_x=content_x;
      int remaining_width=content_width;

      for(int i=0;i<visible_count;i++)
      {
         if(i>0)
         {
            int applied_gap=Gap();

            if(applied_gap>remaining_width)
               applied_gap=remaining_width;

            cursor_x+=applied_gap;
            remaining_width-=applied_gap;
            m_used_width+=applied_gap;
         }

         SNOAT_LayoutItem item;
         if(!GetItem(visible_uids[i],item))
            continue;

         int actual_width=planned_widths[i];

         if(actual_width>remaining_width)
         {
            actual_width=remaining_width;
            m_overflow=true;
         }

         if(actual_width<0)
            actual_width=0;

         const int item_height=ResolveHeight(item,content_height);
         const int item_y=ResolveY(item,
                                   content_y,
                                   content_height,
                                   item_height);

         if(!SetAssignedRect(visible_uids[i],
                             cursor_x,
                             item_y,
                             actual_width,
                             item_height))
         {
            return false;
         }

         cursor_x+=actual_width;
         remaining_width-=actual_width;
         m_used_width+=actual_width;
      }

      return CNOAT_LayoutBase::Reflow();
   }

   bool HasOverflow(void)
   {
      return m_overflow;
   }

   int UsedWidth(void)
   {
      return m_used_width;
   }

   int ContentWidth(void)
   {
      return m_content_width;
   }
};

#endif // __NOAT_HORIZONTAL_LAYOUT_MQH__
