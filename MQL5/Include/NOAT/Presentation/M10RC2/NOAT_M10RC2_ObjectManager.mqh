#ifndef __NOAT_M10RC2_OBJECT_MANAGER_MQH__
#define __NOAT_M10RC2_OBJECT_MANAGER_MQH__

class CNOAT_M10RC2_ObjectManager
  {
private:
   long m_chart;
   string m_prefix;
   long m_creates;
   long m_updates;

   bool Exists(const string name) const { return ObjectFind(m_chart,name)>=0; }

   void Common(const string name)
     {
      ObjectSetInteger(m_chart,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
      ObjectSetInteger(m_chart,name,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(m_chart,name,OBJPROP_SELECTED,false);
      ObjectSetInteger(m_chart,name,OBJPROP_HIDDEN,true);
      ObjectSetInteger(m_chart,name,OBJPROP_BACK,false);
     }

public:
   CNOAT_M10RC2_ObjectManager(void)
     {
      m_chart=0;
      m_prefix="NOAT_M10RC2_";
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

   bool Label(const string id,const string text,const int x,const int y,
              const int size,const color clr,const string font="Consolas")
     {
      string name=Name(id);
      bool created=false;
      if(!Exists(name))
        {
         if(!ObjectCreate(m_chart,name,OBJ_LABEL,0,0,0)) return false;
         created=true;
         m_creates++;
         Common(name);
        }
      else m_updates++;

      ObjectSetInteger(m_chart,name,OBJPROP_TIMEFRAMES,OBJ_ALL_PERIODS);
      ObjectSetInteger(m_chart,name,OBJPROP_XDISTANCE,x);
      ObjectSetInteger(m_chart,name,OBJPROP_YDISTANCE,y);
      ObjectSetInteger(m_chart,name,OBJPROP_ANCHOR,ANCHOR_LEFT_UPPER);
      ObjectSetInteger(m_chart,name,OBJPROP_FONTSIZE,size);
      ObjectSetInteger(m_chart,name,OBJPROP_COLOR,clr);
      ObjectSetString(m_chart,name,OBJPROP_FONT,font);
      ObjectSetString(m_chart,name,OBJPROP_TEXT,text);
      return true;
     }

   bool Panel(const string id,const int x,const int y,const int w,const int h,
              const color bg,const color border)
     {
      string name=Name(id);
      if(!Exists(name))
        {
         if(!ObjectCreate(m_chart,name,OBJ_RECTANGLE_LABEL,0,0,0)) return false;
         m_creates++;
         Common(name);
        }
      else m_updates++;

      ObjectSetInteger(m_chart,name,OBJPROP_TIMEFRAMES,OBJ_ALL_PERIODS);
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

   void Hide(const string id)
     {
      string name=Name(id);
      if(Exists(name))
         ObjectSetInteger(m_chart,name,OBJPROP_TIMEFRAMES,OBJ_NO_PERIODS);
     }

   void HideByStem(const string stem,const int from_index,const int to_index)
     {
      for(int i=from_index;i<=to_index;i++)
        {
         string suffix=IntegerToString(i);
         Hide(stem+suffix);
         Hide(stem+suffix+"_CAP");
         Hide(stem+suffix+"_VAL");
         Hide(stem+suffix+"_DET");
         Hide(stem+suffix+"_TRACK");
         Hide(stem+suffix+"_FILL");
        }
     }

   void DeleteAll(void)
     {
      ObjectsDeleteAll(m_chart,m_prefix);
      ChartRedraw(m_chart);
     }

   void Count(int &total,int &visible,int &hidden,int &labels,int &panels) const
     {
      total=0; visible=0; hidden=0; labels=0; panels=0;
      int all=ObjectsTotal(m_chart,0,-1);
      for(int i=0;i<all;i++)
        {
         string name=ObjectName(m_chart,i,0,-1);
         if(StringFind(name,m_prefix)!=0) continue;
         total++;
         long type=ObjectGetInteger(m_chart,name,OBJPROP_TYPE);
         if(type==OBJ_LABEL) labels++;
         if(type==OBJ_RECTANGLE_LABEL) panels++;
         long tf=ObjectGetInteger(m_chart,name,OBJPROP_TIMEFRAMES);
         if(tf==OBJ_NO_PERIODS) hidden++; else visible++;
        }
     }
  };

#endif
