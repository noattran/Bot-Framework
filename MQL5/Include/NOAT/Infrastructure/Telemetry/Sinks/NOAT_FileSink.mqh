#ifndef __NOAT_FILE_SINK_MQH__
#define __NOAT_FILE_SINK_MQH__

#include "../NOAT_ITelemetrySink.mqh"

class CNOAT_FileSink : public INOAT_TelemetrySink
  {
private:
   string                    m_id;
   bool                      m_enabled;
   ENUM_NOAT_TELEMETRY_LEVEL m_minimum_level;
   string                    m_root_folder;
   string                    m_file_prefix;
   bool                      m_use_common_folder;
   int                       m_flush_every_records;
   int                       m_pending_records;
   int                       m_handle;
   string                    m_open_date_key;
   string                    m_open_path;

   string DateKey(const datetime value) const
     {
      MqlDateTime parts;
      TimeToStruct(value,parts);
      return StringFormat("%04d%02d%02d",parts.year,parts.mon,parts.day);
     }

   string EscapeField(string value) const
     {
      StringReplace(value,"\\","\\\\");
      StringReplace(value,"\t","\\t");
      StringReplace(value,"\r","\\r");
      StringReplace(value,"\n","\\n");
      return value;
     }

   string FormatTimestamp(const datetime value) const
     {
      MqlDateTime parts;
      TimeToStruct(value,parts);
      return StringFormat("%04d-%02d-%02dT%02d:%02d:%02d",
                          parts.year,parts.mon,parts.day,
                          parts.hour,parts.min,parts.sec);
     }

   string FormatRecord(const NOAT_TelemetryRecord &record) const
     {
      string line=FormatTimestamp(record.created_at);
      line+="\t"+NOAT_TelemetryLevelToString(record.level);
      line+="\t"+NOAT_TelemetryKindToString(record.kind);
      line+="\t"+EscapeField(record.source);
      line+="\t"+EscapeField(record.category);
      line+="\t"+EscapeField(record.message);
      line+="\t"+EscapeField(record.symbol);
      line+="\t"+EscapeField(record.strategy_id);
      line+="\t"+EscapeField(record.correlation_id);
      line+="\t"+(string)record.event_sequence;
      line+="\t"+(string)record.sequence;
      line+="\r\n";
      return line;
     }

   bool EnsureFolderPath(const string folder_path,const int common_flag)
     {
      string parts[];
      const ushort separator=StringGetCharacter("\\",0);
      const int count=StringSplit(folder_path,separator,parts);
      if(count<=0) return false;

      string current="";
      for(int i=0;i<count;i++)
        {
         if(StringLen(parts[i])<=0) continue;
         if(StringLen(current)>0) current+="\\";
         current+=parts[i];
         ResetLastError();
         FolderCreate(current,common_flag);
         ResetLastError();
        }
      return true;
     }

   bool EnsureFolder(const string date_key,string &error)
     {
      error="";
      const int common_flag=(m_use_common_folder ? FILE_COMMON : 0);
      if(!EnsureFolderPath(m_root_folder,common_flag))
        {
         error="TELEMETRY_FILE_ROOT_PATH_INVALID";
         return false;
        }
      const string date_folder=m_root_folder+"\\"+date_key;
      if(!EnsureFolderPath(date_folder,common_flag))
        {
         error="TELEMETRY_FILE_DATE_PATH_INVALID";
         return false;
        }
      return true;
     }

   bool OpenForDate(const datetime timestamp,string &error)
     {
      error="";
      const string date_key=DateKey(timestamp);
      if(m_handle!=INVALID_HANDLE && m_open_date_key==date_key) return true;
      CloseHandle();
      if(!EnsureFolder(date_key,error)) return false;

      m_open_path=m_root_folder+"\\"+date_key+"\\"+m_file_prefix+"_"+date_key+".log";
      int flags=FILE_TXT|FILE_READ|FILE_WRITE|FILE_SHARE_READ|FILE_ANSI;
      if(m_use_common_folder) flags|=FILE_COMMON;
      ResetLastError();
      m_handle=FileOpen(m_open_path,flags);
      if(m_handle==INVALID_HANDLE)
        {
         error="TELEMETRY_FILE_OPEN_FAILED:"+(string)GetLastError()+":"+m_open_path;
         ResetLastError();
         return false;
        }
      FileSeek(m_handle,0,SEEK_END);
      m_open_date_key=date_key;
      m_pending_records=0;
      return true;
     }

   void CloseHandle()
     {
      if(m_handle!=INVALID_HANDLE)
        {
         FileFlush(m_handle);
         FileClose(m_handle);
        }
      m_handle=INVALID_HANDLE;
      m_open_date_key="";
      m_open_path="";
      m_pending_records=0;
     }

public:
   CNOAT_FileSink(const string id="FILE",
                  const ENUM_NOAT_TELEMETRY_LEVEL minimum_level=NOAT_TELEMETRY_INFO,
                  const string root_folder="NOAT\\Logs",
                  const string file_prefix="Framework",
                  const bool use_common_folder=false,
                  const int flush_every_records=1)
     {
      m_id=id;
      m_enabled=true;
      m_minimum_level=minimum_level;
      m_root_folder=root_folder;
      m_file_prefix=file_prefix;
      m_use_common_folder=use_common_folder;
      m_flush_every_records=(flush_every_records<1 ? 1 : flush_every_records);
      m_pending_records=0;
      m_handle=INVALID_HANDLE;
      m_open_date_key="";
      m_open_path="";
     }

   virtual string SinkId() const { return m_id; }
   virtual bool IsEnabled() const { return m_enabled; }
   virtual void SetEnabled(const bool enabled)
     {
      m_enabled=enabled;
      if(!enabled) CloseHandle();
     }
   virtual ENUM_NOAT_TELEMETRY_LEVEL MinimumLevel() const { return m_minimum_level; }

   void SetMinimumLevel(const ENUM_NOAT_TELEMETRY_LEVEL level) { m_minimum_level=level; }
   string CurrentPath() const { return m_open_path; }
   bool UsesCommonFolder() const { return m_use_common_folder; }

   virtual bool Write(const NOAT_TelemetryRecord &record,string &error)
     {
      error="";
      if(!m_enabled) return true;
      if(record.level<m_minimum_level) return true;
      if(!record.IsValid()) { error="TELEMETRY_FILE_RECORD_INVALID"; return false; }
      if(!OpenForDate(record.created_at,error)) return false;

      ResetLastError();
      const uint written=FileWriteString(m_handle,FormatRecord(record));
      if(written==0)
        {
         error="TELEMETRY_FILE_WRITE_FAILED:"+(string)GetLastError();
         ResetLastError();
         return false;
        }
      m_pending_records++;
      if(m_pending_records>=m_flush_every_records)
        {
         FileFlush(m_handle);
         m_pending_records=0;
        }
      return true;
     }

   virtual void Flush()
     {
      if(m_handle!=INVALID_HANDLE) FileFlush(m_handle);
      m_pending_records=0;
     }

   virtual void Shutdown()
     {
      CloseHandle();
      m_enabled=false;
     }
  };

#endif
