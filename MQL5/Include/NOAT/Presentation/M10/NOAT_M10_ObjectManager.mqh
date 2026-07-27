#ifndef __NOAT_M10_OBJECT_MANAGER_MQH__
#define __NOAT_M10_OBJECT_MANAGER_MQH__

class CNOAT_M10_ObjectManager
  {
private:
   long   m_chart;
   string m_prefix;
   long   m_creates;
   long   m_updates;

   bool Exists(const string name) const
     {
      return (ObjectFind(m_chart,name)>=0);
     }

public:
   CNOAT_M10_ObjectManager(void)
     {
      m_chart=0;
      m_prefix="NOAT_M10_";
      m_creates=0;
      m_updates=0;
     }

   void Initialize(const long chart_id,const string prefix)
     {
      m_chart=chart_id;
      m_prefix=prefix;
      m_creates=0;
      m_updates=0;
     }

   string Name(const string id) const { return m_prefix+id; }
   long Creates(void) const { return m_creates; }
   long Updates(void) const { return m_updates; }

   bool SetLabel(const string id,
                 const string text,
                 const int x,
                 const int y,
                 const int size,
                 const color clr,
                 const string font="Consolas",
                 const ENUM_ANCHOR_POINT anchor=ANCHOR_LEFT_UPPER)
     {
      string name=Name(id);
      if(!Exists(name))
        {
         if(!ObjectCreate(m_chart,name,OBJ_LABEL,0,0,0))
            return false;
         m_creates++;
         ObjectSetInteger(m_chart,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
         ObjectSetInteger(m_chart,name,OBJPROP_SELECTABLE,false);
         ObjectSetInteger(m_chart,name,OBJPROP_HIDDEN,true);
        }
      else
         m_updates++;

      ObjectSetInteger(m_chart,name,OBJPROP_XDISTANCE,x);
      ObjectSetInteger(m_chart,name,OBJPROP_YDISTANCE,y);
      ObjectSetInteger(m_chart,name,OBJPROP_ANCHOR,anchor);
      ObjectSetInteger(m_chart,name,OBJPROP_FONTSIZE,size);
      ObjectSetInteger(m_chart,name,OBJPROP_COLOR,clr);
      ObjectSetString(m_chart,name,OBJPROP_FONT,font);
      ObjectSetString(m_chart,name,OBJPROP_TEXT,text);
      return true;
     }

   bool SetRectangle(const string id,
                     const int x,
                     const int y,
                     const int w,
                     const int h,
                     const color bg,
                     const color border)
     {
      string name=Name(id);
      if(!Exists(name))
        {
         if(!ObjectCreate(m_chart,name,OBJ_RECTANGLE_LABEL,0,0,0))
            return false;
         m_creates++;
         ObjectSetInteger(m_chart,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
         ObjectSetInteger(m_chart,name,OBJPROP_SELECTABLE,false);
         ObjectSetInteger(m_chart,name,OBJPROP_HIDDEN,true);
        }
      else
         m_updates++;

      ObjectSetInteger(m_chart,name,OBJPROP_XDISTANCE,x);
      ObjectSetInteger(m_chart,name,OBJPROP_YDISTANCE,y);
      ObjectSetInteger(m_chart,name,OBJPROP_XSIZE,w);
      ObjectSetInteger(m_chart,name,OBJPROP_YSIZE,h);
      ObjectSetInteger(m_chart,name,OBJPROP_BGCOLOR,bg);
      ObjectSetInteger(m_chart,name,OBJPROP_BORDER_COLOR,border);
      ObjectSetInteger(m_chart,name,OBJPROP_STYLE,STYLE_SOLID);
      ObjectSetInteger(m_chart,name,OBJPROP_WIDTH,1);
      return true;
     }

   void DeleteAll(void)
     {
      ObjectsDeleteAll(m_chart,m_prefix);
      ChartRedraw(m_chart);
     }

   int Count(void) const
     {
      int total=ObjectsTotal(m_chart,0,-1);
      int count=0;
      for(int i=0;i<total;i++)
        {
         string name=ObjectName(m_chart,i,0,-1);
         if(StringFind(name,m_prefix)==0)
            count++;
        }
      return count;
     }
  };

#endif
