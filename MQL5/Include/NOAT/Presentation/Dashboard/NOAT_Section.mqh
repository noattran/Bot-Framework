#ifndef __NOAT_SECTION_MQH__
#define __NOAT_SECTION_MQH__

#define NOAT_SECTION_MAX_WIDGETS 64

enum ENUM_NOAT_SECTION_CHANGE_REASON
{
   NOAT_SECTION_CHANGE_NONE=0,
   NOAT_SECTION_CHANGE_INITIALIZED,
   NOAT_SECTION_CHANGE_ACTIVATED,
   NOAT_SECTION_CHANGE_DEACTIVATED,
   NOAT_SECTION_CHANGE_ENABLED,
   NOAT_SECTION_CHANGE_DISABLED,
   NOAT_SECTION_CHANGE_VISIBLE,
   NOAT_SECTION_CHANGE_HIDDEN,
   NOAT_SECTION_CHANGE_WIDGET_ADDED,
   NOAT_SECTION_CHANGE_WIDGET_REMOVED,
   NOAT_SECTION_CHANGE_WIDGET_ENABLED,
   NOAT_SECTION_CHANGE_WIDGET_DISABLED,
   NOAT_SECTION_CHANGE_STATE_DIRTY,
   NOAT_SECTION_CHANGE_LAYOUT_DIRTY,
   NOAT_SECTION_CHANGE_RENDERED,
   NOAT_SECTION_CHANGE_SHUTDOWN
};

struct SNOAT_SectionWidgetEntry
{
   string key;
   bool enabled;
};

class CNOAT_Section
{
private:
   string m_name;
   SNOAT_SectionWidgetEntry m_widgets[];
   bool m_initialized;
   bool m_active;
   bool m_enabled;
   bool m_visible;
   bool m_state_dirty;
   bool m_layout_dirty;
   ulong m_revision;
   ENUM_NOAT_SECTION_CHANGE_REASON m_last_change_reason;
   string m_last_error;

   string NormalizeName(const string value)
   {
      string result=value;
      StringTrimLeft(result);
      StringTrimRight(result);
      StringToUpper(result);
      return result;
   }

   int FindWidgetIndex(const string normalized_key)
   {
      for(int i=0;i<ArraySize(m_widgets);i++)
         if(m_widgets[i].key==normalized_key)
            return i;
      return -1;
   }

   void SetError(const string message) { m_last_error=message; }
   void ClearError(void) { m_last_error=""; }

   void TouchState(const ENUM_NOAT_SECTION_CHANGE_REASON reason)
   {
      m_state_dirty=true;
      m_last_change_reason=reason;
      ClearError();
   }

   void TouchLayout(const ENUM_NOAT_SECTION_CHANGE_REASON reason)
   {
      m_layout_dirty=true;
      m_state_dirty=true;
      m_revision++;
      m_last_change_reason=reason;
      ClearError();
   }

public:
   CNOAT_Section(void)
   {
      m_name="";
      ArrayResize(m_widgets,0);
      m_initialized=false;
      m_active=false;
      m_enabled=true;
      m_visible=true;
      m_state_dirty=false;
      m_layout_dirty=false;
      m_revision=0;
      m_last_change_reason=NOAT_SECTION_CHANGE_NONE;
      m_last_error="";
   }

   ~CNOAT_Section(void) { Shutdown(); }

   bool Initialize(const string section_name)
   {
      if(m_initialized) { SetError("Section is already initialized"); return false; }
      const string normalized=NormalizeName(section_name);
      if(normalized=="") { SetError("Section name is empty"); return false; }

      m_name=normalized;
      ArrayResize(m_widgets,0);
      m_initialized=true;
      m_active=false;
      m_enabled=true;
      m_visible=true;
      m_state_dirty=true;
      m_layout_dirty=true;
      m_revision=1;
      m_last_change_reason=NOAT_SECTION_CHANGE_INITIALIZED;
      ClearError();
      return true;
   }

   bool Shutdown(void)
   {
      if(!m_initialized) return true;
      ArrayResize(m_widgets,0);
      m_name="";
      m_active=false;
      m_enabled=true;
      m_visible=true;
      m_state_dirty=false;
      m_layout_dirty=false;
      m_revision=0;
      m_last_change_reason=NOAT_SECTION_CHANGE_SHUTDOWN;
      ClearError();
      m_initialized=false;
      return true;
   }

   bool Update(void)
   {
      if(!m_initialized) { SetError("Section is not initialized"); return false; }
      if(m_state_dirty || m_layout_dirty) return Render();
      ClearError();
      return true;
   }

   bool Render(void)
   {
      if(!m_initialized) { SetError("Section is not initialized"); return false; }
      m_state_dirty=false;
      m_layout_dirty=false;
      m_last_change_reason=NOAT_SECTION_CHANGE_RENDERED;
      ClearError();
      return true;
   }

   bool Activate(void)
   {
      if(!m_initialized) { SetError("Section is not initialized"); return false; }
      if(!m_enabled) { SetError("Disabled section cannot be activated: "+m_name); return false; }
      if(m_active) { ClearError(); return true; }
      m_active=true;
      TouchState(NOAT_SECTION_CHANGE_ACTIVATED);
      return true;
   }

   bool Deactivate(void)
   {
      if(!m_initialized) { SetError("Section is not initialized"); return false; }
      if(!m_active) { ClearError(); return true; }
      m_active=false;
      TouchState(NOAT_SECTION_CHANGE_DEACTIVATED);
      return true;
   }

   bool SetEnabled(const bool enabled)
   {
      if(!m_initialized) { SetError("Section is not initialized"); return false; }
      if(m_enabled==enabled) { ClearError(); return true; }
      if(!enabled && m_active) { SetError("Cannot disable active section: "+m_name); return false; }
      m_enabled=enabled;
      TouchState(enabled ? NOAT_SECTION_CHANGE_ENABLED : NOAT_SECTION_CHANGE_DISABLED);
      return true;
   }

   bool SetVisible(const bool visible)
   {
      if(!m_initialized) { SetError("Section is not initialized"); return false; }
      if(m_visible==visible) { ClearError(); return true; }
      m_visible=visible;
      TouchLayout(visible ? NOAT_SECTION_CHANGE_VISIBLE : NOAT_SECTION_CHANGE_HIDDEN);
      return true;
   }

   bool AddWidget(const string widget_key)
   {
      if(!m_initialized) { SetError("Section is not initialized"); return false; }
      const string normalized=NormalizeName(widget_key);
      if(normalized=="") { SetError("Widget key is empty"); return false; }
      if(FindWidgetIndex(normalized)>=0) { SetError("Duplicate widget: "+normalized); return false; }

      const int count=ArraySize(m_widgets);
      if(count>=NOAT_SECTION_MAX_WIDGETS) { SetError("Widget limit reached"); return false; }
      if(ArrayResize(m_widgets,count+1)!=(count+1)) { SetError("Cannot allocate widget registry"); return false; }

      m_widgets[count].key=normalized;
      m_widgets[count].enabled=true;
      TouchLayout(NOAT_SECTION_CHANGE_WIDGET_ADDED);
      return true;
   }

   bool RemoveWidget(const string widget_key)
   {
      if(!m_initialized) { SetError("Section is not initialized"); return false; }
      const string normalized=NormalizeName(widget_key);
      const int index=FindWidgetIndex(normalized);
      if(index<0) { SetError("Widget not found: "+normalized); return false; }

      const int count=ArraySize(m_widgets);
      for(int i=index;i<count-1;i++) m_widgets[i]=m_widgets[i+1];
      if(ArrayResize(m_widgets,count-1)!=(count-1)) { SetError("Cannot resize widget registry"); return false; }

      TouchLayout(NOAT_SECTION_CHANGE_WIDGET_REMOVED);
      return true;
   }

   bool SetWidgetEnabled(const string widget_key,const bool enabled)
   {
      if(!m_initialized) { SetError("Section is not initialized"); return false; }
      const string normalized=NormalizeName(widget_key);
      const int index=FindWidgetIndex(normalized);
      if(index<0) { SetError("Widget not found: "+normalized); return false; }
      if(m_widgets[index].enabled==enabled) { ClearError(); return true; }

      m_widgets[index].enabled=enabled;
      TouchLayout(enabled ? NOAT_SECTION_CHANGE_WIDGET_ENABLED : NOAT_SECTION_CHANGE_WIDGET_DISABLED);
      return true;
   }

   bool MarkStateDirty(void)
   {
      if(!m_initialized) { SetError("Section is not initialized"); return false; }
      TouchState(NOAT_SECTION_CHANGE_STATE_DIRTY);
      return true;
   }

   bool MarkLayoutDirty(void)
   {
      if(!m_initialized) { SetError("Section is not initialized"); return false; }
      TouchLayout(NOAT_SECTION_CHANGE_LAYOUT_DIRTY);
      return true;
   }

   bool MarkDirty(void) { return MarkStateDirty(); }

   bool IsInitialized(void) { return m_initialized; }
   bool IsActive(void) { return m_active; }
   bool IsEnabled(void) { return m_enabled; }
   bool IsVisible(void) { return m_visible; }
   bool IsDirty(void) { return m_state_dirty || m_layout_dirty; }
   bool IsStateDirty(void) { return m_state_dirty; }
   bool IsLayoutDirty(void) { return m_layout_dirty; }
   int WidgetCount(void) { return ArraySize(m_widgets); }
   ulong Revision(void) { return m_revision; }
   string Name(void) { return m_name; }

   string WidgetKey(const int index)
   {
      if(index<0 || index>=ArraySize(m_widgets)) return "";
      return m_widgets[index].key;
   }

   bool HasWidget(const string widget_key)
   {
      return FindWidgetIndex(NormalizeName(widget_key))>=0;
   }

   bool IsWidgetEnabled(const string widget_key)
   {
      const int index=FindWidgetIndex(NormalizeName(widget_key));
      if(index<0) return false;
      return m_widgets[index].enabled;
   }

   ENUM_NOAT_SECTION_CHANGE_REASON LastChangeReason(void) { return m_last_change_reason; }
   string LastError(void) { return m_last_error; }
};

#endif
