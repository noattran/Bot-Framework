#property strict
#property version "1.00"
#include "../../../Include/NOAT/Presentation/Dashboard/Widgets/NOAT_ValueWidget.mqh"

#define VALUE_COUNT 4
#define STRESS_ITERATIONS 1000

CNOAT_ValueWidget g_values[VALUE_COUNT];
int g_step=0;

bool Check(const bool ok,const string op,const int index=-1)
{
   if(ok) return true;
   string err="";
   if(index>=0 && index<VALUE_COUNT)
   {
      err=g_values[index].LastValueError();
      if(err=="") err=g_values[index].LastError();
   }
   Print("M08-002-009 FAIL: ",op," | error=",err);
   return false;
}

bool InitValue(const int i,const string id,const string label,const int owner,
               const int decimals,const string prefix,const string suffix,
               const string unit,const string token)
{
   if(!Check(g_values[i].Initialize(id,label),"Initialize",i)) return false;
   if(!Check(g_values[i].AttachOwnerUid(owner),"Attach owner",i)) return false;
   if(!Check(g_values[i].SetRect(10,10+i*32,260,28),"Set rect",i)) return false;
   if(!Check(g_values[i].SetDecimals(decimals),"Set decimals",i)) return false;
   if(!Check(g_values[i].SetPrefix(prefix),"Set prefix",i)) return false;
   if(!Check(g_values[i].SetSuffix(suffix),"Set suffix",i)) return false;
   if(!Check(g_values[i].SetUnit(unit),"Set unit",i)) return false;
   if(!Check(g_values[i].SetColorToken(token),"Set token",i)) return false;
   return Check(g_values[i].Update(),"Initial update",i);
}

bool ContractChecks()
{
   CNOAT_ValueWidget p;
   if(!p.Initialize("PROBE","Probe")) return false;
   if(p.SetDecimals(-1)) return false;
   if(p.SetDecimals(NOAT_VALUE_MAX_DECIMALS+1)) return false;
   if(p.SetFallbackText("")) return false;
   if(p.SetColorToken("")) return false;
   double invalid=MathSqrt(-1.0);
   if(p.SetValue(invalid)) return false;
   p.Shutdown();
   return true;
}

bool FormattingChecks()
{
   if(!g_values[0].SetValue(12.3456)) return false;
   if(g_values[0].DisplayText()!="12.35 pts") return false;

   if(!g_values[1].SetValue(-123.4)) return false;
   if(g_values[1].DisplayText()!="$-123.40") return false;

   if(!g_values[1].SetShowNegativeSign(false)) return false;
   if(g_values[1].DisplayText()!="$123.40") return false;

   if(!g_values[2].SetInvalid()) return false;
   if(g_values[2].DisplayText()!="-- %") return false;

   Print("M08-002-009 FORMATTING PASS");
   return true;
}

bool DirtyChecks()
{
   ulong r=g_values[0].Revision();
   if(!g_values[0].SetValue(25.75)) return false;
   if(g_values[0].Revision()!=r) return false;
   if(!g_values[0].IsStateDirty()) return false;
   if(!g_values[0].Update()) return false;

   r=g_values[0].Revision();
   if(!g_values[0].SetDecimals(3)) return false;
   if(g_values[0].Revision()!=r+1) return false;
   if(!g_values[0].IsLayoutDirty()) return false;
   if(!g_values[0].Update()) return false;

   Print("M08-002-009 DIRTY SEMANTICS PASS");
   return true;
}

bool Stress()
{
   ulong r=g_values[3].Revision();

   for(int i=0;i<STRESS_ITERATIONS;i++)
   {
      if(!g_values[3].SetValue((double)i/10.0)) return false;
      if(!g_values[3].Update()) return false;
   }

   if(g_values[3].Revision()!=r) return false;
   if(g_values[3].DisplayText()!="99.9 ms") return false;

   PrintFormat("M08-002-009 STRESS PASS iterations=%d revision=%I64u mutation=%s render=%s",
               STRESS_ITERATIONS,
               g_values[3].Revision(),
               g_values[3].LastValueMutationText(),
               g_values[3].LastRenderResultText());
   return true;
}

int OnInit()
{
   if(!InitValue(0,"SPREAD_VALUE","Spread",1001,2,"","","pts","TEXT_PRIMARY"))
      return INIT_FAILED;
   if(!InitValue(1,"PNL_VALUE","PNL",1002,2,"$","","","TEXT_SUCCESS"))
      return INIT_FAILED;
   if(!InitValue(2,"LOAD_VALUE","Load",1003,0,"","","%","TEXT_WARNING"))
      return INIT_FAILED;
   if(!InitValue(3,"LATENCY_VALUE","Latency",1004,1,"","","ms","TEXT_MUTED"))
      return INIT_FAILED;

   if(!ContractChecks()) return INIT_FAILED;
   if(!FormattingChecks()) return INIT_FAILED;
   if(!DirtyChecks()) return INIT_FAILED;
   if(!Stress()) return INIT_FAILED;

   EventSetTimer(2);
   PrintFormat("M08-002-009 VALUE WIDGET SANDBOX ONLINE values=%d",VALUE_COUNT);
   return INIT_SUCCEEDED;
}

void OnTimer()
{
   int i=g_step%VALUE_COUNT;
   double v=((double)(g_step-5))*1.25;

   Check(g_values[i].SetValue(v),"Set timer value",i);

   if(g_step%4==0)
      Check(g_values[i].SetColorToken(v<0.0 ? "TEXT_DANGER" : "TEXT_SUCCESS"),
            "Set timer token",i);

   if(g_step%7==0)
      Check(g_values[i].SetDecimals((g_values[i].Decimals()+1)%4),
            "Rotate decimals",i);

   Check(g_values[i].Update(),"Timer update",i);

   PrintFormat("M08-002-009 Value updated: %s | raw=%.8f | display=%s | valid=%s | token=%s | revision=%I64u | value_mutation=%s | widget_mutation=%s | render=%s",
               g_values[i].Id(),
               g_values[i].Value(),
               g_values[i].DisplayText(),
               g_values[i].IsValueValid() ? "true" : "false",
               g_values[i].ColorToken(),
               g_values[i].Revision(),
               g_values[i].LastValueMutationText(),
               g_values[i].LastMutationReasonText(),
               g_values[i].LastRenderResultText());
   g_step++;
}

void OnTick()
{
   for(int i=0;i<VALUE_COUNT;i++) g_values[i].Update();
}

void OnDeinit(const int reason)
{
   EventKillTimer();
   for(int i=0;i<VALUE_COUNT;i++) g_values[i].Shutdown();
   PrintFormat("M08-002-009 VALUE WIDGET SANDBOX OFFLINE reason=%d",reason);
}
