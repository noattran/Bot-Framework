M07-001 RC4 compile fix

Changed files:
1. MQL5/Include/NOAT/Infrastructure/Event/NOAT_EventDispatcher.mqh
   - Added backward-compatible Subscribe(INOAT_EventListener &listener, ...)
     overload.
   - Existing pointer API remains unchanged.

2. MQL5/Include/NOAT/Infrastructure/Telemetry/NOAT_TelemetryManager.mqh
   - Removed invalid C++-style cast of `this`.
   - Calls the new reference overload directly.

Compile target:
MQL5/Experts/NOAT/CompileTest/Test_M07_Telemetry_RC1.mq5
