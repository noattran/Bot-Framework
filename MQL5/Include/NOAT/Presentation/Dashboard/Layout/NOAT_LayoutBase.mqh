#ifndef __NOAT_LAYOUT_BASE_MQH__
#define __NOAT_LAYOUT_BASE_MQH__

//+------------------------------------------------------------------+
//| NOAT Framework                                                   |
//| Product Version   : 1.00                                         |
//| Module            : Dashboard / Layout                           |
//| Commit            : M08-002-005 RC2                              |
//| File              : NOAT_LayoutBase.mqh                          |
//|                                                                  |
//| Responsibility: common layout lifecycle, container geometry,     |
//| item registry, size policies, constraints and diagnostics.       |
//|                                                                  |
//| No Widget object ownership.                                      |
//| No Chart Object creation.                                        |
//| No Renderer or Theme dependency.                                 |
//| No concrete placement algorithm.                                 |
//+------------------------------------------------------------------+

#define NOAT_LAYOUT_OWNER_NONE     -1
#define NOAT_LAYOUT_ITEM_UID_NONE  -1
#define NOAT_LAYOUT_MAX_ITEMS     128
#define NOAT_LAYOUT_WEIGHT_MIN      0.0

enum ENUM_NOAT_LAYOUT_TYPE
{
   NOAT_LAYOUT_TYPE_UNKNOWN=0,
   NOAT_LAYOUT_TYPE_BASE,
   NOAT_LAYOUT_TYPE_VERTICAL,
   NOAT_LAYOUT_TYPE_HORIZONTAL,
   NOAT_LAYOUT_TYPE_GRID,
   NOAT_LAYOUT_TYPE_FLOW,
   NOAT_LAYOUT_TYPE_CUSTOM
};

enum ENUM_NOAT_LAYOUT_ALIGN
{
   NOAT_LAYOUT_ALIGN_START=0,
   NOAT_LAYOUT_ALIGN_CENTER,
   NOAT_LAYOUT_ALIGN_END,
   NOAT_LAYOUT_ALIGN_STRETCH
};

enum ENUM_NOAT_LAYOUT_SIZE_MODE
{
   NOAT_LAYOUT_SIZE_MODE_FIXED=0,
   NOAT_LAYOUT_SIZE_MODE_AUTO,
   NOAT_LAYOUT_SIZE_MODE_FILL
};

enum ENUM_NOAT_LAYOUT_MUTATION_REASON
{
   NOAT_LAYOUT_MUTATION_NONE=0,
   NOAT_LAYOUT_MUTATION_INITIALIZED,
   NOAT_LAYOUT_MUTATION_SHUTDOWN,
   NOAT_LAYOUT_MUTATION_OWNER_ATTACHED,
   NOAT_LAYOUT_MUTATION_OWNER_DETACHED,
   NOAT_LAYOUT_MUTATION_ENABLED,
   NOAT_LAYOUT_MUTATION_DISABLED,
   NOAT_LAYOUT_MUTATION_VISIBLE,
   NOAT_LAYOUT_MUTATION_HIDDEN,
   NOAT_LAYOUT_MUTATION_BOUNDS,
   NOAT_LAYOUT_MUTATION_PADDING,
   NOAT_LAYOUT_MUTATION_GAP,
   NOAT_LAYOUT_MUTATION_ITEM_ADDED,
   NOAT_LAYOUT_MUTATION_ITEM_REMOVED,
   NOAT_LAYOUT_MUTATION_ITEM_ENABLED,
   NOAT_LAYOUT_MUTATION_ITEM_DISABLED,
   NOAT_LAYOUT_MUTATION_ITEM_VISIBLE,
   NOAT_LAYOUT_MUTATION_ITEM_HIDDEN,
   NOAT_LAYOUT_MUTATION_ITEM_WIDTH_POLICY,
   NOAT_LAYOUT_MUTATION_ITEM_HEIGHT_POLICY,
   NOAT_LAYOUT_MUTATION_ITEM_MIN_SIZE,
   NOAT_LAYOUT_MUTATION_ITEM_MAX_SIZE,
   NOAT_LAYOUT_MUTATION_ITEM_WEIGHT,
   NOAT_LAYOUT_MUTATION_ITEM_ALIGN,
   NOAT_LAYOUT_MUTATION_STATE_DIRTY,
   NOAT_LAYOUT_MUTATION_STRUCTURE_DIRTY
};

enum ENUM_NOAT_LAYOUT_RESULT
{
   NOAT_LAYOUT_RESULT_NONE=0,
   NOAT_LAYOUT_RESULT_SUCCESS,
   NOAT_LAYOUT_RESULT_SKIPPED,
   NOAT_LAYOUT_RESULT_FAILED
};

struct SNOAT_LayoutRect
{
   int x;
   int y;
   int width;
   int height;
};

struct SNOAT_LayoutSpacing
{
   int left;
   int top;
   int right;
   int bottom;
};

struct SNOAT_LayoutSizePolicy
{
   ENUM_NOAT_LAYOUT_SIZE_MODE mode;
   int                        value;
};

struct SNOAT_LayoutItem
{
   int                    widget_uid;
   bool                   enabled;
   bool                   visible;

   SNOAT_LayoutSizePolicy width_policy;
   SNOAT_LayoutSizePolicy height_policy;

   int                    min_width;
   int                    min_height;
   int                    max_width;
   int                    max_height;
   bool                   max_width_unbounded;
   bool                   max_height_unbounded;

   double                 weight;
   ENUM_NOAT_LAYOUT_ALIGN align;

   SNOAT_LayoutRect       assigned_rect;
};

class CNOAT_LayoutBase
{
private:
   string                           m_id;
   ENUM_NOAT_LAYOUT_TYPE            m_type;
   int                              m_owner_uid;

   bool                             m_initialized;
   bool                             m_enabled;
   bool                             m_visible;
   bool                             m_state_dirty;
   bool                             m_structure_dirty;

   SNOAT_LayoutRect                 m_bounds;
   SNOAT_LayoutSpacing              m_padding;
   int                              m_gap;

   SNOAT_LayoutItem                 m_items[];

   ulong                            m_revision;
   ENUM_NOAT_LAYOUT_MUTATION_REASON m_last_mutation_reason;
   ENUM_NOAT_LAYOUT_RESULT          m_last_layout_result;
   string                           m_last_error;

   string NormalizeId(const string value)
   {
      string result=value;
      StringTrimLeft(result);
      StringTrimRight(result);
      StringToUpper(result);
      return result;
   }

   bool IsNonNegative(const int value)
   {
      return value>=0;
   }

   void ClearError(void)
   {
      m_last_error="";
   }

   void SetError(const string message)
   {
      m_last_error=message;
   }

   void TouchState(const ENUM_NOAT_LAYOUT_MUTATION_REASON reason)
   {
      m_state_dirty=true;
      m_last_mutation_reason=reason;
      ClearError();
   }

   void TouchStructure(const ENUM_NOAT_LAYOUT_MUTATION_REASON reason)
   {
      m_structure_dirty=true;
      m_state_dirty=true;
      m_revision++;
      m_last_mutation_reason=reason;
      ClearError();
   }

   int FindItemIndex(const int widget_uid)
   {
      const int count=ArraySize(m_items);
      for(int i=0;i<count;i++)
      {
         if(m_items[i].widget_uid==widget_uid)
            return i;
      }
      return -1;
   }

   bool ValidateSizePolicy(const ENUM_NOAT_LAYOUT_SIZE_MODE mode,
                           const int value)
   {
      if(mode==NOAT_LAYOUT_SIZE_MODE_FIXED)
         return value>=0;

      if(mode==NOAT_LAYOUT_SIZE_MODE_AUTO ||
         mode==NOAT_LAYOUT_SIZE_MODE_FILL)
         return value==0;

      return false;
   }

   void ResetAssignedRect(SNOAT_LayoutItem &item)
   {
      item.assigned_rect.x=0;
      item.assigned_rect.y=0;
      item.assigned_rect.width=0;
      item.assigned_rect.height=0;
   }

public:
   CNOAT_LayoutBase(void)
   {
      m_id="";
      m_type=NOAT_LAYOUT_TYPE_UNKNOWN;
      m_owner_uid=NOAT_LAYOUT_OWNER_NONE;

      m_initialized=false;
      m_enabled=true;
      m_visible=true;
      m_state_dirty=false;
      m_structure_dirty=false;

      m_bounds.x=0;
      m_bounds.y=0;
      m_bounds.width=0;
      m_bounds.height=0;

      m_padding.left=0;
      m_padding.top=0;
      m_padding.right=0;
      m_padding.bottom=0;

      m_gap=0;
      ArrayResize(m_items,0);

      m_revision=0;
      m_last_mutation_reason=NOAT_LAYOUT_MUTATION_NONE;
      m_last_layout_result=NOAT_LAYOUT_RESULT_NONE;
      m_last_error="";
   }

   virtual ~CNOAT_LayoutBase(void)
   {
      Shutdown();
   }

   virtual bool Initialize(const string layout_id,
                           const ENUM_NOAT_LAYOUT_TYPE layout_type)
   {
      if(m_initialized)
      {
         SetError("Layout is already initialized");
         return false;
      }

      const string normalized=NormalizeId(layout_id);
      if(normalized=="")
      {
         SetError("Layout id is empty");
         return false;
      }

      if(layout_type==NOAT_LAYOUT_TYPE_UNKNOWN)
      {
         SetError("Layout type is unknown");
         return false;
      }

      m_id=normalized;
      m_type=layout_type;
      m_owner_uid=NOAT_LAYOUT_OWNER_NONE;

      m_initialized=true;
      m_enabled=true;
      m_visible=true;
      m_state_dirty=true;
      m_structure_dirty=true;

      m_bounds.x=0;
      m_bounds.y=0;
      m_bounds.width=0;
      m_bounds.height=0;

      m_padding.left=0;
      m_padding.top=0;
      m_padding.right=0;
      m_padding.bottom=0;

      m_gap=0;
      ArrayResize(m_items,0);

      m_revision=1;
      m_last_mutation_reason=NOAT_LAYOUT_MUTATION_INITIALIZED;
      m_last_layout_result=NOAT_LAYOUT_RESULT_NONE;
      ClearError();
      return true;
   }

   virtual bool Shutdown(void)
   {
      if(!m_initialized)
         return true;

      m_id="";
      m_type=NOAT_LAYOUT_TYPE_UNKNOWN;
      m_owner_uid=NOAT_LAYOUT_OWNER_NONE;

      m_enabled=true;
      m_visible=true;
      m_state_dirty=false;
      m_structure_dirty=false;

      m_bounds.x=0;
      m_bounds.y=0;
      m_bounds.width=0;
      m_bounds.height=0;

      m_padding.left=0;
      m_padding.top=0;
      m_padding.right=0;
      m_padding.bottom=0;

      m_gap=0;
      ArrayResize(m_items,0);

      m_revision=0;
      m_last_mutation_reason=NOAT_LAYOUT_MUTATION_SHUTDOWN;
      m_last_layout_result=NOAT_LAYOUT_RESULT_NONE;
      ClearError();
      m_initialized=false;
      return true;
   }

   virtual bool Update(void)
   {
      if(!m_initialized)
      {
         SetError("Layout is not initialized");
         m_last_layout_result=NOAT_LAYOUT_RESULT_FAILED;
         return false;
      }

      if(m_state_dirty || m_structure_dirty)
         return Reflow();

      m_last_layout_result=NOAT_LAYOUT_RESULT_SKIPPED;
      ClearError();
      return true;
   }

   virtual bool Reflow(void)
   {
      if(!m_initialized)
      {
         SetError("Layout is not initialized");
         m_last_layout_result=NOAT_LAYOUT_RESULT_FAILED;
         return false;
      }

      m_state_dirty=false;
      m_structure_dirty=false;
      m_last_layout_result=NOAT_LAYOUT_RESULT_SUCCESS;
      ClearError();
      return true;
   }

   bool AttachOwnerUid(const int owner_uid)
   {
      if(!m_initialized)
      {
         SetError("Layout is not initialized");
         return false;
      }

      if(owner_uid<0)
      {
         SetError("Owner uid must be non-negative");
         return false;
      }

      if(m_owner_uid!=NOAT_LAYOUT_OWNER_NONE)
      {
         SetError("Layout already has an owner");
         return false;
      }

      m_owner_uid=owner_uid;
      TouchStructure(NOAT_LAYOUT_MUTATION_OWNER_ATTACHED);
      return true;
   }

   bool DetachOwnerUid(void)
   {
      if(!m_initialized)
      {
         SetError("Layout is not initialized");
         return false;
      }

      if(m_owner_uid==NOAT_LAYOUT_OWNER_NONE)
      {
         ClearError();
         return true;
      }

      m_owner_uid=NOAT_LAYOUT_OWNER_NONE;
      TouchStructure(NOAT_LAYOUT_MUTATION_OWNER_DETACHED);
      return true;
   }

   bool SetEnabled(const bool enabled)
   {
      if(!m_initialized)
      {
         SetError("Layout is not initialized");
         return false;
      }

      if(m_enabled==enabled)
      {
         ClearError();
         return true;
      }

      m_enabled=enabled;
      TouchState(enabled ? NOAT_LAYOUT_MUTATION_ENABLED
                         : NOAT_LAYOUT_MUTATION_DISABLED);
      return true;
   }

   bool SetVisible(const bool visible)
   {
      if(!m_initialized)
      {
         SetError("Layout is not initialized");
         return false;
      }

      if(m_visible==visible)
      {
         ClearError();
         return true;
      }

      m_visible=visible;
      TouchStructure(visible ? NOAT_LAYOUT_MUTATION_VISIBLE
                             : NOAT_LAYOUT_MUTATION_HIDDEN);
      return true;
   }

   bool SetBounds(const int x,const int y,
                  const int width,const int height)
   {
      if(!m_initialized)
      {
         SetError("Layout is not initialized");
         return false;
      }

      if(!IsNonNegative(x) || !IsNonNegative(y) ||
         !IsNonNegative(width) || !IsNonNegative(height))
      {
         SetError("Layout bounds must be non-negative");
         return false;
      }

      if(m_bounds.x==x && m_bounds.y==y &&
         m_bounds.width==width && m_bounds.height==height)
      {
         ClearError();
         return true;
      }

      m_bounds.x=x;
      m_bounds.y=y;
      m_bounds.width=width;
      m_bounds.height=height;
      TouchStructure(NOAT_LAYOUT_MUTATION_BOUNDS);
      return true;
   }

   bool SetPadding(const int left,const int top,
                   const int right,const int bottom)
   {
      if(!m_initialized)
      {
         SetError("Layout is not initialized");
         return false;
      }

      if(!IsNonNegative(left) || !IsNonNegative(top) ||
         !IsNonNegative(right) || !IsNonNegative(bottom))
      {
         SetError("Layout padding must be non-negative");
         return false;
      }

      if(m_padding.left==left && m_padding.top==top &&
         m_padding.right==right && m_padding.bottom==bottom)
      {
         ClearError();
         return true;
      }

      m_padding.left=left;
      m_padding.top=top;
      m_padding.right=right;
      m_padding.bottom=bottom;
      TouchStructure(NOAT_LAYOUT_MUTATION_PADDING);
      return true;
   }

   bool SetGap(const int gap)
   {
      if(!m_initialized)
      {
         SetError("Layout is not initialized");
         return false;
      }

      if(gap<0)
      {
         SetError("Layout gap must be non-negative");
         return false;
      }

      if(m_gap==gap)
      {
         ClearError();
         return true;
      }

      m_gap=gap;
      TouchStructure(NOAT_LAYOUT_MUTATION_GAP);
      return true;
   }

   bool AddItem(const int widget_uid)
   {
      if(!m_initialized)
      {
         SetError("Layout is not initialized");
         return false;
      }

      if(widget_uid<0)
      {
         SetError("Widget uid must be non-negative");
         return false;
      }

      if(FindItemIndex(widget_uid)>=0)
      {
         SetError("Duplicate widget uid");
         return false;
      }

      const int count=ArraySize(m_items);
      if(count>=NOAT_LAYOUT_MAX_ITEMS)
      {
         SetError("Layout item limit reached");
         return false;
      }

      if(ArrayResize(m_items,count+1)!=(count+1))
      {
         SetError("Cannot allocate layout item registry");
         return false;
      }

      m_items[count].widget_uid=widget_uid;
      m_items[count].enabled=true;
      m_items[count].visible=true;

      m_items[count].width_policy.mode=NOAT_LAYOUT_SIZE_MODE_AUTO;
      m_items[count].width_policy.value=0;
      m_items[count].height_policy.mode=NOAT_LAYOUT_SIZE_MODE_AUTO;
      m_items[count].height_policy.value=0;

      m_items[count].min_width=0;
      m_items[count].min_height=0;
      m_items[count].max_width=0;
      m_items[count].max_height=0;
      m_items[count].max_width_unbounded=true;
      m_items[count].max_height_unbounded=true;

      m_items[count].weight=0.0;
      m_items[count].align=NOAT_LAYOUT_ALIGN_STRETCH;
      ResetAssignedRect(m_items[count]);

      TouchStructure(NOAT_LAYOUT_MUTATION_ITEM_ADDED);
      return true;
   }

   bool RemoveItem(const int widget_uid)
   {
      if(!m_initialized)
      {
         SetError("Layout is not initialized");
         return false;
      }

      const int index=FindItemIndex(widget_uid);
      if(index<0)
      {
         SetError("Layout item not found");
         return false;
      }

      const int count=ArraySize(m_items);
      for(int i=index;i<count-1;i++)
         m_items[i]=m_items[i+1];

      if(ArrayResize(m_items,count-1)!=(count-1))
      {
         SetError("Cannot resize layout item registry");
         return false;
      }

      TouchStructure(NOAT_LAYOUT_MUTATION_ITEM_REMOVED);
      return true;
   }

   bool SetItemEnabled(const int widget_uid,const bool enabled)
   {
      if(!m_initialized)
      {
         SetError("Layout is not initialized");
         return false;
      }

      const int index=FindItemIndex(widget_uid);
      if(index<0)
      {
         SetError("Layout item not found");
         return false;
      }

      if(m_items[index].enabled==enabled)
      {
         ClearError();
         return true;
      }

      m_items[index].enabled=enabled;
      TouchState(enabled ? NOAT_LAYOUT_MUTATION_ITEM_ENABLED
                         : NOAT_LAYOUT_MUTATION_ITEM_DISABLED);
      return true;
   }

   bool SetItemVisible(const int widget_uid,const bool visible)
   {
      if(!m_initialized)
      {
         SetError("Layout is not initialized");
         return false;
      }

      const int index=FindItemIndex(widget_uid);
      if(index<0)
      {
         SetError("Layout item not found");
         return false;
      }

      if(m_items[index].visible==visible)
      {
         ClearError();
         return true;
      }

      m_items[index].visible=visible;
      TouchStructure(visible ? NOAT_LAYOUT_MUTATION_ITEM_VISIBLE
                             : NOAT_LAYOUT_MUTATION_ITEM_HIDDEN);
      return true;
   }

   bool SetItemWidthPolicy(const int widget_uid,
                           const ENUM_NOAT_LAYOUT_SIZE_MODE mode,
                           const int value=0)
   {
      if(!m_initialized)
      {
         SetError("Layout is not initialized");
         return false;
      }

      if(!ValidateSizePolicy(mode,value))
      {
         SetError("Invalid width policy");
         return false;
      }

      const int index=FindItemIndex(widget_uid);
      if(index<0)
      {
         SetError("Layout item not found");
         return false;
      }

      if(m_items[index].width_policy.mode==mode &&
         m_items[index].width_policy.value==value)
      {
         ClearError();
         return true;
      }

      m_items[index].width_policy.mode=mode;
      m_items[index].width_policy.value=value;
      TouchStructure(NOAT_LAYOUT_MUTATION_ITEM_WIDTH_POLICY);
      return true;
   }

   bool SetItemHeightPolicy(const int widget_uid,
                            const ENUM_NOAT_LAYOUT_SIZE_MODE mode,
                            const int value=0)
   {
      if(!m_initialized)
      {
         SetError("Layout is not initialized");
         return false;
      }

      if(!ValidateSizePolicy(mode,value))
      {
         SetError("Invalid height policy");
         return false;
      }

      const int index=FindItemIndex(widget_uid);
      if(index<0)
      {
         SetError("Layout item not found");
         return false;
      }

      if(m_items[index].height_policy.mode==mode &&
         m_items[index].height_policy.value==value)
      {
         ClearError();
         return true;
      }

      m_items[index].height_policy.mode=mode;
      m_items[index].height_policy.value=value;
      TouchStructure(NOAT_LAYOUT_MUTATION_ITEM_HEIGHT_POLICY);
      return true;
   }

   bool SetItemPreferredSize(const int widget_uid,
                             const ENUM_NOAT_LAYOUT_SIZE_MODE width_mode,
                             const int width_value,
                             const ENUM_NOAT_LAYOUT_SIZE_MODE height_mode,
                             const int height_value)
   {
      if(!SetItemWidthPolicy(widget_uid,width_mode,width_value))
         return false;

      if(!SetItemHeightPolicy(widget_uid,height_mode,height_value))
         return false;

      return true;
   }

   bool SetItemMinSize(const int widget_uid,
                       const int width,const int height)
   {
      if(!m_initialized)
      {
         SetError("Layout is not initialized");
         return false;
      }

      if(width<0 || height<0)
      {
         SetError("Minimum size must be non-negative");
         return false;
      }

      const int index=FindItemIndex(widget_uid);
      if(index<0)
      {
         SetError("Layout item not found");
         return false;
      }

      if(!m_items[index].max_width_unbounded &&
         width>m_items[index].max_width)
      {
         SetError("Minimum width exceeds maximum width");
         return false;
      }

      if(!m_items[index].max_height_unbounded &&
         height>m_items[index].max_height)
      {
         SetError("Minimum height exceeds maximum height");
         return false;
      }

      if(m_items[index].min_width==width &&
         m_items[index].min_height==height)
      {
         ClearError();
         return true;
      }

      m_items[index].min_width=width;
      m_items[index].min_height=height;
      TouchStructure(NOAT_LAYOUT_MUTATION_ITEM_MIN_SIZE);
      return true;
   }

   bool SetItemMaxSize(const int widget_uid,
                       const int width,const int height,
                       const bool width_unbounded=false,
                       const bool height_unbounded=false)
   {
      if(!m_initialized)
      {
         SetError("Layout is not initialized");
         return false;
      }

      if((!width_unbounded && width<0) ||
         (!height_unbounded && height<0))
      {
         SetError("Maximum size must be non-negative or unbounded");
         return false;
      }

      const int index=FindItemIndex(widget_uid);
      if(index<0)
      {
         SetError("Layout item not found");
         return false;
      }

      if(!width_unbounded && m_items[index].min_width>width)
      {
         SetError("Maximum width is below minimum width");
         return false;
      }

      if(!height_unbounded && m_items[index].min_height>height)
      {
         SetError("Maximum height is below minimum height");
         return false;
      }

      if(m_items[index].max_width==width &&
         m_items[index].max_height==height &&
         m_items[index].max_width_unbounded==width_unbounded &&
         m_items[index].max_height_unbounded==height_unbounded)
      {
         ClearError();
         return true;
      }

      m_items[index].max_width=width;
      m_items[index].max_height=height;
      m_items[index].max_width_unbounded=width_unbounded;
      m_items[index].max_height_unbounded=height_unbounded;
      TouchStructure(NOAT_LAYOUT_MUTATION_ITEM_MAX_SIZE);
      return true;
   }

   bool SetItemWeight(const int widget_uid,const double weight)
   {
      if(!m_initialized)
      {
         SetError("Layout is not initialized");
         return false;
      }

      if(weight<NOAT_LAYOUT_WEIGHT_MIN)
      {
         SetError("Layout item weight must be non-negative");
         return false;
      }

      const int index=FindItemIndex(widget_uid);
      if(index<0)
      {
         SetError("Layout item not found");
         return false;
      }

      if(m_items[index].weight==weight)
      {
         ClearError();
         return true;
      }

      m_items[index].weight=weight;
      TouchStructure(NOAT_LAYOUT_MUTATION_ITEM_WEIGHT);
      return true;
   }

   bool SetItemAlign(const int widget_uid,
                     const ENUM_NOAT_LAYOUT_ALIGN align)
   {
      if(!m_initialized)
      {
         SetError("Layout is not initialized");
         return false;
      }

      const int index=FindItemIndex(widget_uid);
      if(index<0)
      {
         SetError("Layout item not found");
         return false;
      }

      if(m_items[index].align==align)
      {
         ClearError();
         return true;
      }

      m_items[index].align=align;
      TouchStructure(NOAT_LAYOUT_MUTATION_ITEM_ALIGN);
      return true;
   }

   bool MarkStateDirty(void)
   {
      if(!m_initialized)
      {
         SetError("Layout is not initialized");
         return false;
      }

      TouchState(NOAT_LAYOUT_MUTATION_STATE_DIRTY);
      return true;
   }

   bool MarkStructureDirty(void)
   {
      if(!m_initialized)
      {
         SetError("Layout is not initialized");
         return false;
      }

      TouchStructure(NOAT_LAYOUT_MUTATION_STRUCTURE_DIRTY);
      return true;
   }

   bool IsInitialized(void) { return m_initialized; }
   bool IsEnabled(void) { return m_enabled; }
   bool IsVisible(void) { return m_visible; }
   bool IsStateDirty(void) { return m_state_dirty; }
   bool IsStructureDirty(void) { return m_structure_dirty; }
   bool IsDirty(void) { return (m_state_dirty || m_structure_dirty); }
   bool HasOwner(void) { return m_owner_uid!=NOAT_LAYOUT_OWNER_NONE; }

   string Id(void) { return m_id; }
   ENUM_NOAT_LAYOUT_TYPE Type(void) { return m_type; }
   int OwnerUid(void) { return m_owner_uid; }
   int Gap(void) { return m_gap; }
   int ItemCount(void) { return ArraySize(m_items); }
   ulong Revision(void) { return m_revision; }

   int X(void) { return m_bounds.x; }
   int Y(void) { return m_bounds.y; }
   int Width(void) { return m_bounds.width; }
   int Height(void) { return m_bounds.height; }

   int PaddingLeft(void) { return m_padding.left; }
   int PaddingTop(void) { return m_padding.top; }
   int PaddingRight(void) { return m_padding.right; }
   int PaddingBottom(void) { return m_padding.bottom; }

   bool HasItem(const int widget_uid)
   {
      return FindItemIndex(widget_uid)>=0;
   }

   int ItemUid(const int index)
   {
      if(index<0 || index>=ArraySize(m_items))
         return NOAT_LAYOUT_ITEM_UID_NONE;
      return m_items[index].widget_uid;
   }

   bool GetItem(const int widget_uid,SNOAT_LayoutItem &item)
   {
      const int index=FindItemIndex(widget_uid);
      if(index<0)
         return false;

      item=m_items[index];
      return true;
   }

   bool SetAssignedRect(const int widget_uid,
                        const int x,const int y,
                        const int width,const int height)
   {
      if(!m_initialized)
      {
         SetError("Layout is not initialized");
         return false;
      }

      if(!IsNonNegative(x) || !IsNonNegative(y) ||
         !IsNonNegative(width) || !IsNonNegative(height))
      {
         SetError("Assigned rectangle must be non-negative");
         return false;
      }

      const int index=FindItemIndex(widget_uid);
      if(index<0)
      {
         SetError("Layout item not found");
         return false;
      }

      m_items[index].assigned_rect.x=x;
      m_items[index].assigned_rect.y=y;
      m_items[index].assigned_rect.width=width;
      m_items[index].assigned_rect.height=height;
      ClearError();
      return true;
   }

   ENUM_NOAT_LAYOUT_MUTATION_REASON LastMutationReason(void)
   {
      return m_last_mutation_reason;
   }

   ENUM_NOAT_LAYOUT_RESULT LastLayoutResult(void)
   {
      return m_last_layout_result;
   }

   string LastMutationReasonText(void)
   {
      switch(m_last_mutation_reason)
      {
         case NOAT_LAYOUT_MUTATION_INITIALIZED:        return "INITIALIZED";
         case NOAT_LAYOUT_MUTATION_SHUTDOWN:           return "SHUTDOWN";
         case NOAT_LAYOUT_MUTATION_OWNER_ATTACHED:     return "OWNER_ATTACHED";
         case NOAT_LAYOUT_MUTATION_OWNER_DETACHED:     return "OWNER_DETACHED";
         case NOAT_LAYOUT_MUTATION_ENABLED:            return "ENABLED";
         case NOAT_LAYOUT_MUTATION_DISABLED:           return "DISABLED";
         case NOAT_LAYOUT_MUTATION_VISIBLE:            return "VISIBLE";
         case NOAT_LAYOUT_MUTATION_HIDDEN:             return "HIDDEN";
         case NOAT_LAYOUT_MUTATION_BOUNDS:             return "BOUNDS";
         case NOAT_LAYOUT_MUTATION_PADDING:            return "PADDING";
         case NOAT_LAYOUT_MUTATION_GAP:                return "GAP";
         case NOAT_LAYOUT_MUTATION_ITEM_ADDED:         return "ITEM_ADDED";
         case NOAT_LAYOUT_MUTATION_ITEM_REMOVED:       return "ITEM_REMOVED";
         case NOAT_LAYOUT_MUTATION_ITEM_ENABLED:       return "ITEM_ENABLED";
         case NOAT_LAYOUT_MUTATION_ITEM_DISABLED:      return "ITEM_DISABLED";
         case NOAT_LAYOUT_MUTATION_ITEM_VISIBLE:       return "ITEM_VISIBLE";
         case NOAT_LAYOUT_MUTATION_ITEM_HIDDEN:        return "ITEM_HIDDEN";
         case NOAT_LAYOUT_MUTATION_ITEM_WIDTH_POLICY:  return "ITEM_WIDTH_POLICY";
         case NOAT_LAYOUT_MUTATION_ITEM_HEIGHT_POLICY: return "ITEM_HEIGHT_POLICY";
         case NOAT_LAYOUT_MUTATION_ITEM_MIN_SIZE:      return "ITEM_MIN_SIZE";
         case NOAT_LAYOUT_MUTATION_ITEM_MAX_SIZE:      return "ITEM_MAX_SIZE";
         case NOAT_LAYOUT_MUTATION_ITEM_WEIGHT:        return "ITEM_WEIGHT";
         case NOAT_LAYOUT_MUTATION_ITEM_ALIGN:         return "ITEM_ALIGN";
         case NOAT_LAYOUT_MUTATION_STATE_DIRTY:        return "STATE_DIRTY";
         case NOAT_LAYOUT_MUTATION_STRUCTURE_DIRTY:    return "STRUCTURE_DIRTY";
         default:                                      return "NONE";
      }
   }

   string LastLayoutResultText(void)
   {
      switch(m_last_layout_result)
      {
         case NOAT_LAYOUT_RESULT_SUCCESS: return "SUCCESS";
         case NOAT_LAYOUT_RESULT_SKIPPED: return "SKIPPED";
         case NOAT_LAYOUT_RESULT_FAILED:  return "FAILED";
         default:                         return "NONE";
      }
   }

   string LastError(void) { return m_last_error; }
};

#endif // __NOAT_LAYOUT_BASE_MQH__
