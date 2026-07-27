#ifndef __NOAT_WIDGET_BASE_MQH__
#define __NOAT_WIDGET_BASE_MQH__

//+------------------------------------------------------------------+
//| NOAT Framework                                                   |
//| Product Version   : 1.00                                         |
//| Module            : Dashboard / Widget                           |
//| Commit            : M08-002-004 RC2                              |
//| File              : NOAT_WidgetBase.mqh                          |
//|                                                                  |
//| Responsibility: common widget identity, lifecycle, state,        |
//| geometry, ownership metadata and dirty management.               |
//|                                                                  |
//| No Chart Object creation.                                        |
//| No Renderer dependency.                                          |
//| No Theme dependency.                                             |
//| No direct ownership of Section object.                            |
//+------------------------------------------------------------------+

#define NOAT_WIDGET_OWNER_NONE       -1
#define NOAT_WIDGET_SIZE_MIN          0

enum ENUM_NOAT_WIDGET_TYPE
{
   NOAT_WIDGET_TYPE_UNKNOWN=0,
   NOAT_WIDGET_TYPE_LABEL,
   NOAT_WIDGET_TYPE_VALUE,
   NOAT_WIDGET_TYPE_STATUS,
   NOAT_WIDGET_TYPE_PROGRESS,
   NOAT_WIDGET_TYPE_SEPARATOR,
   NOAT_WIDGET_TYPE_CUSTOM
};

enum ENUM_NOAT_WIDGET_MUTATION_REASON
{
   NOAT_WIDGET_MUTATION_NONE=0,
   NOAT_WIDGET_MUTATION_INITIALIZED,
   NOAT_WIDGET_MUTATION_SHUTDOWN,
   NOAT_WIDGET_MUTATION_ENABLED,
   NOAT_WIDGET_MUTATION_DISABLED,
   NOAT_WIDGET_MUTATION_VISIBLE,
   NOAT_WIDGET_MUTATION_HIDDEN,
   NOAT_WIDGET_MUTATION_OWNER_ATTACHED,
   NOAT_WIDGET_MUTATION_OWNER_DETACHED,
   NOAT_WIDGET_MUTATION_POSITION,
   NOAT_WIDGET_MUTATION_SIZE,
   NOAT_WIDGET_MUTATION_RECT,
   NOAT_WIDGET_MUTATION_MARGIN,
   NOAT_WIDGET_MUTATION_PADDING,
   NOAT_WIDGET_MUTATION_STATE_DIRTY,
   NOAT_WIDGET_MUTATION_LAYOUT_DIRTY
};

enum ENUM_NOAT_WIDGET_RENDER_RESULT
{
   NOAT_WIDGET_RENDER_NONE=0,
   NOAT_WIDGET_RENDER_SUCCESS,
   NOAT_WIDGET_RENDER_SKIPPED,
   NOAT_WIDGET_RENDER_FAILED
};

struct SNOAT_WidgetRect
{
   int x;
   int y;
   int width;
   int height;
};

struct SNOAT_WidgetSpacing
{
   int left;
   int top;
   int right;
   int bottom;
};

class CNOAT_WidgetBase
{
private:
   string                           m_id;
   ENUM_NOAT_WIDGET_TYPE            m_type;
   int                              m_owner_uid;

   bool                             m_initialized;
   bool                             m_enabled;
   bool                             m_visible;
   bool                             m_state_dirty;
   bool                             m_layout_dirty;

   SNOAT_WidgetRect                 m_rect;
   SNOAT_WidgetSpacing              m_margin;
   SNOAT_WidgetSpacing              m_padding;

   ulong                            m_revision;
   ENUM_NOAT_WIDGET_MUTATION_REASON m_last_mutation_reason;
   ENUM_NOAT_WIDGET_RENDER_RESULT   m_last_render_result;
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

   void TouchState(const ENUM_NOAT_WIDGET_MUTATION_REASON reason)
   {
      m_state_dirty=true;
      m_last_mutation_reason=reason;
      ClearError();
   }

   void TouchLayout(const ENUM_NOAT_WIDGET_MUTATION_REASON reason)
   {
      m_layout_dirty=true;
      m_state_dirty=true;
      m_revision++;
      m_last_mutation_reason=reason;
      ClearError();
   }

public:
   CNOAT_WidgetBase(void)
   {
      m_id="";
      m_type=NOAT_WIDGET_TYPE_UNKNOWN;
      m_owner_uid=NOAT_WIDGET_OWNER_NONE;

      m_initialized=false;
      m_enabled=true;
      m_visible=true;
      m_state_dirty=false;
      m_layout_dirty=false;

      m_rect.x=0;
      m_rect.y=0;
      m_rect.width=0;
      m_rect.height=0;

      m_margin.left=0;
      m_margin.top=0;
      m_margin.right=0;
      m_margin.bottom=0;

      m_padding.left=0;
      m_padding.top=0;
      m_padding.right=0;
      m_padding.bottom=0;

      m_revision=0;
      m_last_mutation_reason=NOAT_WIDGET_MUTATION_NONE;
      m_last_render_result=NOAT_WIDGET_RENDER_NONE;
      m_last_error="";
   }

   virtual ~CNOAT_WidgetBase(void)
   {
      Shutdown();
   }

   virtual bool Initialize(const string widget_id,
                           const ENUM_NOAT_WIDGET_TYPE widget_type)
   {
      if(m_initialized)
      {
         SetError("Widget is already initialized");
         return false;
      }

      const string normalized=NormalizeId(widget_id);
      if(normalized=="")
      {
         SetError("Widget id is empty");
         return false;
      }

      if(widget_type==NOAT_WIDGET_TYPE_UNKNOWN)
      {
         SetError("Widget type is unknown");
         return false;
      }

      m_id=normalized;
      m_type=widget_type;
      m_owner_uid=NOAT_WIDGET_OWNER_NONE;

      m_initialized=true;
      m_enabled=true;
      m_visible=true;
      m_state_dirty=true;
      m_layout_dirty=true;

      m_rect.x=0;
      m_rect.y=0;
      m_rect.width=0;
      m_rect.height=0;

      m_margin.left=0;
      m_margin.top=0;
      m_margin.right=0;
      m_margin.bottom=0;

      m_padding.left=0;
      m_padding.top=0;
      m_padding.right=0;
      m_padding.bottom=0;

      m_revision=1;
      m_last_mutation_reason=NOAT_WIDGET_MUTATION_INITIALIZED;
      m_last_render_result=NOAT_WIDGET_RENDER_NONE;
      ClearError();
      return true;
   }

   virtual bool Shutdown(void)
   {
      if(!m_initialized)
         return true;

      m_id="";
      m_type=NOAT_WIDGET_TYPE_UNKNOWN;
      m_owner_uid=NOAT_WIDGET_OWNER_NONE;

      m_enabled=true;
      m_visible=true;
      m_state_dirty=false;
      m_layout_dirty=false;

      m_rect.x=0;
      m_rect.y=0;
      m_rect.width=0;
      m_rect.height=0;

      m_margin.left=0;
      m_margin.top=0;
      m_margin.right=0;
      m_margin.bottom=0;

      m_padding.left=0;
      m_padding.top=0;
      m_padding.right=0;
      m_padding.bottom=0;

      m_revision=0;
      m_last_mutation_reason=NOAT_WIDGET_MUTATION_SHUTDOWN;
      m_last_render_result=NOAT_WIDGET_RENDER_NONE;
      ClearError();
      m_initialized=false;
      return true;
   }

   virtual bool Update(void)
   {
      if(!m_initialized)
      {
         SetError("Widget is not initialized");
         m_last_render_result=NOAT_WIDGET_RENDER_FAILED;
         return false;
      }

      if(m_state_dirty || m_layout_dirty)
         return Render();

      m_last_render_result=NOAT_WIDGET_RENDER_SKIPPED;
      ClearError();
      return true;
   }

   // RC2 integration hook. Derived widgets/renderer will override later.
   virtual bool Render(void)
   {
      if(!m_initialized)
      {
         SetError("Widget is not initialized");
         m_last_render_result=NOAT_WIDGET_RENDER_FAILED;
         return false;
      }

      m_state_dirty=false;
      m_layout_dirty=false;
      m_last_render_result=NOAT_WIDGET_RENDER_SUCCESS;
      ClearError();
      return true;
   }

   bool AttachOwnerUid(const int owner_uid)
   {
      if(!m_initialized)
      {
         SetError("Widget is not initialized");
         return false;
      }

      if(owner_uid<0)
      {
         SetError("Owner uid must be non-negative");
         return false;
      }

      if(m_owner_uid!=NOAT_WIDGET_OWNER_NONE)
      {
         SetError("Widget already has an owner");
         return false;
      }

      m_owner_uid=owner_uid;
      TouchLayout(NOAT_WIDGET_MUTATION_OWNER_ATTACHED);
      return true;
   }

   bool DetachOwnerUid(void)
   {
      if(!m_initialized)
      {
         SetError("Widget is not initialized");
         return false;
      }

      if(m_owner_uid==NOAT_WIDGET_OWNER_NONE)
      {
         ClearError();
         return true;
      }

      m_owner_uid=NOAT_WIDGET_OWNER_NONE;
      TouchLayout(NOAT_WIDGET_MUTATION_OWNER_DETACHED);
      return true;
   }

   // RC1 compatibility aliases.
   bool AttachOwnerSection(const int section_uid)
   {
      return AttachOwnerUid(section_uid);
   }

   bool DetachOwnerSection(void)
   {
      return DetachOwnerUid();
   }

   bool SetEnabled(const bool enabled)
   {
      if(!m_initialized)
      {
         SetError("Widget is not initialized");
         return false;
      }

      if(m_enabled==enabled)
      {
         ClearError();
         return true;
      }

      m_enabled=enabled;
      TouchState(enabled ? NOAT_WIDGET_MUTATION_ENABLED
                         : NOAT_WIDGET_MUTATION_DISABLED);
      return true;
   }

   bool SetVisible(const bool visible)
   {
      if(!m_initialized)
      {
         SetError("Widget is not initialized");
         return false;
      }

      if(m_visible==visible)
      {
         ClearError();
         return true;
      }

      m_visible=visible;
      TouchLayout(visible ? NOAT_WIDGET_MUTATION_VISIBLE
                          : NOAT_WIDGET_MUTATION_HIDDEN);
      return true;
   }

   bool SetPosition(const int x,const int y)
   {
      if(!m_initialized)
      {
         SetError("Widget is not initialized");
         return false;
      }

      if(!IsNonNegative(x) || !IsNonNegative(y))
      {
         SetError("Widget coordinates must be non-negative");
         return false;
      }

      if(m_rect.x==x && m_rect.y==y)
      {
         ClearError();
         return true;
      }

      m_rect.x=x;
      m_rect.y=y;
      TouchLayout(NOAT_WIDGET_MUTATION_POSITION);
      return true;
   }

   bool SetSize(const int width,const int height)
   {
      if(!m_initialized)
      {
         SetError("Widget is not initialized");
         return false;
      }

      if(width<NOAT_WIDGET_SIZE_MIN || height<NOAT_WIDGET_SIZE_MIN)
      {
         SetError("Widget size must be non-negative");
         return false;
      }

      if(m_rect.width==width && m_rect.height==height)
      {
         ClearError();
         return true;
      }

      m_rect.width=width;
      m_rect.height=height;
      TouchLayout(NOAT_WIDGET_MUTATION_SIZE);
      return true;
   }

   bool SetRect(const int x,const int y,const int width,const int height)
   {
      if(!m_initialized)
      {
         SetError("Widget is not initialized");
         return false;
      }

      if(!IsNonNegative(x) || !IsNonNegative(y) ||
         width<NOAT_WIDGET_SIZE_MIN || height<NOAT_WIDGET_SIZE_MIN)
      {
         SetError("Widget rectangle contains negative values");
         return false;
      }

      if(m_rect.x==x && m_rect.y==y &&
         m_rect.width==width && m_rect.height==height)
      {
         ClearError();
         return true;
      }

      m_rect.x=x;
      m_rect.y=y;
      m_rect.width=width;
      m_rect.height=height;
      TouchLayout(NOAT_WIDGET_MUTATION_RECT);
      return true;
   }

   bool SetMargin(const int left,const int top,
                  const int right,const int bottom)
   {
      if(!m_initialized)
      {
         SetError("Widget is not initialized");
         return false;
      }

      if(!IsNonNegative(left) || !IsNonNegative(top) ||
         !IsNonNegative(right) || !IsNonNegative(bottom))
      {
         SetError("Widget margin must be non-negative");
         return false;
      }

      if(m_margin.left==left && m_margin.top==top &&
         m_margin.right==right && m_margin.bottom==bottom)
      {
         ClearError();
         return true;
      }

      m_margin.left=left;
      m_margin.top=top;
      m_margin.right=right;
      m_margin.bottom=bottom;
      TouchLayout(NOAT_WIDGET_MUTATION_MARGIN);
      return true;
   }

   bool SetPadding(const int left,const int top,
                   const int right,const int bottom)
   {
      if(!m_initialized)
      {
         SetError("Widget is not initialized");
         return false;
      }

      if(!IsNonNegative(left) || !IsNonNegative(top) ||
         !IsNonNegative(right) || !IsNonNegative(bottom))
      {
         SetError("Widget padding must be non-negative");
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
      TouchLayout(NOAT_WIDGET_MUTATION_PADDING);
      return true;
   }

   bool MarkStateDirty(void)
   {
      if(!m_initialized)
      {
         SetError("Widget is not initialized");
         return false;
      }

      TouchState(NOAT_WIDGET_MUTATION_STATE_DIRTY);
      return true;
   }

   bool MarkLayoutDirty(void)
   {
      if(!m_initialized)
      {
         SetError("Widget is not initialized");
         return false;
      }

      TouchLayout(NOAT_WIDGET_MUTATION_LAYOUT_DIRTY);
      return true;
   }

   bool IsInitialized(void) { return m_initialized; }
   bool IsEnabled(void)     { return m_enabled; }
   bool IsVisible(void)     { return m_visible; }
   bool IsStateDirty(void)  { return m_state_dirty; }
   bool IsLayoutDirty(void) { return m_layout_dirty; }
   bool IsDirty(void)       { return (m_state_dirty || m_layout_dirty); }
   bool HasOwner(void)      { return m_owner_uid!=NOAT_WIDGET_OWNER_NONE; }

   // RC1 compatibility alias.
   bool HasOwnerSection(void) { return HasOwner(); }

   string Id(void) { return m_id; }
   ENUM_NOAT_WIDGET_TYPE Type(void) { return m_type; }
   int OwnerUid(void) { return m_owner_uid; }

   // RC1 compatibility alias.
   int OwnerSectionId(void) { return OwnerUid(); }

   ulong Revision(void) { return m_revision; }

   int X(void)      { return m_rect.x; }
   int Y(void)      { return m_rect.y; }
   int Width(void)  { return m_rect.width; }
   int Height(void) { return m_rect.height; }

   int MarginLeft(void)   { return m_margin.left; }
   int MarginTop(void)    { return m_margin.top; }
   int MarginRight(void)  { return m_margin.right; }
   int MarginBottom(void) { return m_margin.bottom; }

   int PaddingLeft(void)   { return m_padding.left; }
   int PaddingTop(void)    { return m_padding.top; }
   int PaddingRight(void)  { return m_padding.right; }
   int PaddingBottom(void) { return m_padding.bottom; }

   SNOAT_WidgetRect Rect(void) { return m_rect; }
   SNOAT_WidgetSpacing Margin(void) { return m_margin; }
   SNOAT_WidgetSpacing Padding(void) { return m_padding; }

   ENUM_NOAT_WIDGET_MUTATION_REASON LastMutationReason(void)
   {
      return m_last_mutation_reason;
   }

   ENUM_NOAT_WIDGET_RENDER_RESULT LastRenderResult(void)
   {
      return m_last_render_result;
   }

   string LastMutationReasonText(void)
   {
      switch(m_last_mutation_reason)
      {
         case NOAT_WIDGET_MUTATION_INITIALIZED:    return "INITIALIZED";
         case NOAT_WIDGET_MUTATION_SHUTDOWN:       return "SHUTDOWN";
         case NOAT_WIDGET_MUTATION_ENABLED:        return "ENABLED";
         case NOAT_WIDGET_MUTATION_DISABLED:       return "DISABLED";
         case NOAT_WIDGET_MUTATION_VISIBLE:        return "VISIBLE";
         case NOAT_WIDGET_MUTATION_HIDDEN:         return "HIDDEN";
         case NOAT_WIDGET_MUTATION_OWNER_ATTACHED: return "OWNER_ATTACHED";
         case NOAT_WIDGET_MUTATION_OWNER_DETACHED: return "OWNER_DETACHED";
         case NOAT_WIDGET_MUTATION_POSITION:       return "POSITION";
         case NOAT_WIDGET_MUTATION_SIZE:           return "SIZE";
         case NOAT_WIDGET_MUTATION_RECT:           return "RECT";
         case NOAT_WIDGET_MUTATION_MARGIN:         return "MARGIN";
         case NOAT_WIDGET_MUTATION_PADDING:        return "PADDING";
         case NOAT_WIDGET_MUTATION_STATE_DIRTY:    return "STATE_DIRTY";
         case NOAT_WIDGET_MUTATION_LAYOUT_DIRTY:   return "LAYOUT_DIRTY";
         default:                                  return "NONE";
      }
   }

   string LastRenderResultText(void)
   {
      switch(m_last_render_result)
      {
         case NOAT_WIDGET_RENDER_SUCCESS: return "SUCCESS";
         case NOAT_WIDGET_RENDER_SKIPPED: return "SKIPPED";
         case NOAT_WIDGET_RENDER_FAILED:  return "FAILED";
         default:                         return "NONE";
      }
   }

   string LastError(void) { return m_last_error; }
};

#endif // __NOAT_WIDGET_BASE_MQH__
