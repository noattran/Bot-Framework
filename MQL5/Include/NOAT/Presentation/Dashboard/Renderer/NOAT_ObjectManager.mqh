#ifndef __NOAT_OBJECT_MANAGER_RC2_MQH__
#define __NOAT_OBJECT_MANAGER_RC2_MQH__

#define NOAT_OBJECT_CACHE_MAX 512

struct SNOAT_ObjectCacheEntry
{
   string name;
   ENUM_OBJECT type;
   bool exists;

   int x;
   int y;
   int width;
   int height;
   int font_size;
   ENUM_ANCHOR_POINT anchor;

   color foreground;
   color background;
   color border;

   string text;
   string font;
};

class CNOAT_ObjectManager
{
private:
   long m_chart_id;
   string m_prefix;
   bool m_initialized;
   bool m_batch_mode;
   bool m_redraw_pending;

   SNOAT_ObjectCacheEntry m_cache[];

   ulong m_create_calls;
   ulong m_set_calls;
   ulong m_skip_calls;
   ulong m_delete_calls;
   ulong m_redraw_calls;
   ulong m_batch_count;

   string m_last_error;

   int FindIndex(const string name)
   {
      for(int i=0;i<ArraySize(m_cache);i++)
         if(m_cache[i].name==name)
            return i;

      return -1;
   }

   bool AddEntry(const string name,const ENUM_OBJECT type)
   {
      const int count=ArraySize(m_cache);

      if(count>=NOAT_OBJECT_CACHE_MAX)
      {
         m_last_error="Object cache limit reached";
         return false;
      }

      if(ArrayResize(m_cache,count+1)!=(count+1))
      {
         m_last_error="Cannot allocate object cache";
         return false;
      }

      m_cache[count].name=name;
      m_cache[count].type=type;
      m_cache[count].exists=false;
      m_cache[count].x=-1;
      m_cache[count].y=-1;
      m_cache[count].width=-1;
      m_cache[count].height=-1;
      m_cache[count].font_size=-1;
      m_cache[count].anchor=ANCHOR_LEFT_UPPER;
      m_cache[count].foreground=clrNONE;
      m_cache[count].background=clrNONE;
      m_cache[count].border=clrNONE;
      m_cache[count].text="";
      m_cache[count].font="";
      return true;
   }

   void MarkVisualChange(void)
   {
      m_redraw_pending=true;

      if(!m_batch_mode)
         Flush();
   }

public:
   CNOAT_ObjectManager(void)
   {
      m_chart_id=0;
      m_prefix="NOAT";
      m_initialized=false;
      m_batch_mode=false;
      m_redraw_pending=false;

      ArrayResize(m_cache,0);

      m_create_calls=0;
      m_set_calls=0;
      m_skip_calls=0;
      m_delete_calls=0;
      m_redraw_calls=0;
      m_batch_count=0;

      m_last_error="";
   }

   ~CNOAT_ObjectManager(void)
   {
      Shutdown();
   }

   bool Initialize(const long chart_id,const string prefix)
   {
      if(m_initialized)
      {
         m_last_error="Object manager is already initialized";
         return false;
      }

      string normalized=prefix;
      StringTrimLeft(normalized);
      StringTrimRight(normalized);

      if(normalized=="")
      {
         m_last_error="Object prefix is empty";
         return false;
      }

      m_chart_id=chart_id;
      m_prefix=normalized;
      m_initialized=true;
      m_batch_mode=false;
      m_redraw_pending=false;

      ArrayResize(m_cache,0);

      m_create_calls=0;
      m_set_calls=0;
      m_skip_calls=0;
      m_delete_calls=0;
      m_redraw_calls=0;
      m_batch_count=0;

      m_last_error="";
      return true;
   }

   bool Shutdown(void)
   {
      if(m_initialized)
         DeleteAll();

      ArrayResize(m_cache,0);
      m_chart_id=0;
      m_prefix="NOAT";
      m_initialized=false;
      m_batch_mode=false;
      m_redraw_pending=false;
      m_last_error="";
      return true;
   }

   void BeginBatch(void)
   {
      if(!m_initialized)
         return;

      m_batch_mode=true;
      m_batch_count++;
   }

   bool EndBatch(void)
   {
      if(!m_initialized)
         return false;

      m_batch_mode=false;
      return Flush();
   }

   bool Flush(void)
   {
      if(!m_initialized)
         return false;

      if(!m_redraw_pending)
         return true;

      ChartRedraw(m_chart_id);
      m_redraw_calls++;
      m_redraw_pending=false;
      return true;
   }

   string BuildName(const string widget_id,const string role)
   {
      string normalized_role=role;
      StringTrimLeft(normalized_role);
      StringTrimRight(normalized_role);
      StringToUpper(normalized_role);

      return m_prefix+"_"+widget_id+"_"+normalized_role;
   }

   bool EnsureObject(const string name,const ENUM_OBJECT type)
   {
      if(!m_initialized)
      {
         m_last_error="Object manager is not initialized";
         return false;
      }

      int index=FindIndex(name);

      if(index<0)
      {
         if(!AddEntry(name,type))
            return false;

         index=ArraySize(m_cache)-1;
      }

      if(ObjectFind(m_chart_id,name)>=0)
      {
         m_cache[index].exists=true;
         return true;
      }

      ResetLastError();

      if(!ObjectCreate(m_chart_id,name,type,0,0,0))
      {
         m_last_error=StringFormat(
            "ObjectCreate failed: %s error=%d",
            name,
            GetLastError()
         );
         return false;
      }

      ObjectSetInteger(m_chart_id,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
      ObjectSetInteger(m_chart_id,name,OBJPROP_HIDDEN,true);
      ObjectSetInteger(m_chart_id,name,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(m_chart_id,name,OBJPROP_SELECTED,false);
      ObjectSetInteger(m_chart_id,name,OBJPROP_BACK,false);

      m_cache[index].type=type;
      m_cache[index].exists=true;
      m_create_calls++;
      MarkVisualChange();
      return true;
   }

   bool SetLabel(const string name,
                 const int x,
                 const int y,
                 const string text,
                 const string font,
                 const int font_size,
                 const color foreground,
                 const ENUM_ANCHOR_POINT anchor=ANCHOR_LEFT_UPPER)
   {
      if(!EnsureObject(name,OBJ_LABEL))
         return false;

      const int index=FindIndex(name);

      if(m_cache[index].x!=x)
      {
         ObjectSetInteger(m_chart_id,name,OBJPROP_XDISTANCE,x);
         m_cache[index].x=x;
         m_set_calls++;
         MarkVisualChange();
      }
      else m_skip_calls++;

      if(m_cache[index].y!=y)
      {
         ObjectSetInteger(m_chart_id,name,OBJPROP_YDISTANCE,y);
         m_cache[index].y=y;
         m_set_calls++;
         MarkVisualChange();
      }
      else m_skip_calls++;

      if(m_cache[index].font_size!=font_size)
      {
         ObjectSetInteger(m_chart_id,name,OBJPROP_FONTSIZE,font_size);
         m_cache[index].font_size=font_size;
         m_set_calls++;
         MarkVisualChange();
      }
      else m_skip_calls++;

      if(m_cache[index].foreground!=foreground)
      {
         ObjectSetInteger(m_chart_id,name,OBJPROP_COLOR,foreground);
         m_cache[index].foreground=foreground;
         m_set_calls++;
         MarkVisualChange();
      }
      else m_skip_calls++;

      if(m_cache[index].anchor!=anchor)
      {
         ObjectSetInteger(m_chart_id,name,OBJPROP_ANCHOR,anchor);
         m_cache[index].anchor=anchor;
         m_set_calls++;
         MarkVisualChange();
      }
      else m_skip_calls++;

      if(m_cache[index].text!=text)
      {
         ObjectSetString(m_chart_id,name,OBJPROP_TEXT,text);
         m_cache[index].text=text;
         m_set_calls++;
         MarkVisualChange();
      }
      else m_skip_calls++;

      if(m_cache[index].font!=font)
      {
         ObjectSetString(m_chart_id,name,OBJPROP_FONT,font);
         m_cache[index].font=font;
         m_set_calls++;
         MarkVisualChange();
      }
      else m_skip_calls++;

      return true;
   }

   bool SetRectangle(const string name,
                     const int x,
                     const int y,
                     const int width,
                     const int height,
                     const color background,
                     const color border)
   {
      if(!EnsureObject(name,OBJ_RECTANGLE_LABEL))
         return false;

      const int index=FindIndex(name);

      if(m_cache[index].x!=x)
      {
         ObjectSetInteger(m_chart_id,name,OBJPROP_XDISTANCE,x);
         m_cache[index].x=x;
         m_set_calls++;
         MarkVisualChange();
      }
      else m_skip_calls++;

      if(m_cache[index].y!=y)
      {
         ObjectSetInteger(m_chart_id,name,OBJPROP_YDISTANCE,y);
         m_cache[index].y=y;
         m_set_calls++;
         MarkVisualChange();
      }
      else m_skip_calls++;

      if(m_cache[index].width!=width)
      {
         ObjectSetInteger(m_chart_id,name,OBJPROP_XSIZE,width);
         m_cache[index].width=width;
         m_set_calls++;
         MarkVisualChange();
      }
      else m_skip_calls++;

      if(m_cache[index].height!=height)
      {
         ObjectSetInteger(m_chart_id,name,OBJPROP_YSIZE,height);
         m_cache[index].height=height;
         m_set_calls++;
         MarkVisualChange();
      }
      else m_skip_calls++;

      if(m_cache[index].background!=background)
      {
         ObjectSetInteger(m_chart_id,name,OBJPROP_BGCOLOR,background);
         m_cache[index].background=background;
         m_set_calls++;
         MarkVisualChange();
      }
      else m_skip_calls++;

      if(m_cache[index].border!=border)
      {
         ObjectSetInteger(m_chart_id,name,OBJPROP_BORDER_COLOR,border);
         m_cache[index].border=border;
         m_set_calls++;
         MarkVisualChange();
      }
      else m_skip_calls++;

      return true;
   }

   bool DeleteObject(const string name)
   {
      const int index=FindIndex(name);

      if(ObjectFind(m_chart_id,name)>=0)
      {
         if(!ObjectDelete(m_chart_id,name))
         {
            m_last_error=StringFormat(
               "ObjectDelete failed: %s error=%d",
               name,
               GetLastError()
            );
            return false;
         }

         m_delete_calls++;
         MarkVisualChange();
      }

      if(index>=0)
         m_cache[index].exists=false;

      return true;
   }

   bool DeleteAll(void)
   {
      bool ok=true;

      BeginBatch();

      for(int i=0;i<ArraySize(m_cache);i++)
      {
         if(!DeleteObject(m_cache[i].name))
            ok=false;
      }

      EndBatch();
      return ok;
   }

   bool IsInitialized(void){ return m_initialized; }
   int CacheCount(void){ return ArraySize(m_cache); }
   ulong CreateCalls(void){ return m_create_calls; }
   ulong SetCalls(void){ return m_set_calls; }
   ulong SkipCalls(void){ return m_skip_calls; }
   ulong DeleteCalls(void){ return m_delete_calls; }
   ulong RedrawCalls(void){ return m_redraw_calls; }
   ulong BatchCount(void){ return m_batch_count; }
   string LastError(void){ return m_last_error; }
};

#endif
