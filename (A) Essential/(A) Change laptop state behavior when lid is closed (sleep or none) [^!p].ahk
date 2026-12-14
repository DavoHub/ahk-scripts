iniPath := A_ScriptDir . "\PowerSettings.ini"

PowerActions := { 0: "PowerActionNone"
                , 1: "PowerActionReserved"
                , 2: "PowerActionSleep"
                , 3: "PowerActionHibernate"
                , 4: "PowerActionShutdown"
                , 5: "PowerActionShutdownReset"
                , 6: "PowerActionShutdownOff"
                , 7: "PowerActionWarmEject"
                , 8: "PowerActionDisplayOff" }
                
VarSetCapacity(SYSTEM_POWER_POLICY, 232)
SystemPowerPolicyAc := 0
SystemPowerPolicyDc := 1

for k, v in ["Ac", "Dc"] {
   IniRead, prev%v%LidActionName, % iniPath, LidPowerAction, % v, % " "
   for k, action in PowerActions {
      if (action = prev%v%LidActionName)
         prev%v%LidAction := k
   }
   if (prev%v%LidAction = "") {
      DllCall("PowrProf\CallNtPowerInformation", "UInt", SystemPowerPolicy%v%, "Ptr", 0, "UInt", 0, "Ptr", &SYSTEM_POWER_POLICY, "UInt", 232)
      prev%v%LidAction := NumGet(SYSTEM_POWER_POLICY, 28, "UInt")
      IniWrite, % prev%v%LidActionName := PowerActions[prev%v%LidAction], % iniPath, LidPowerAction, % v
   }
}
Return

^!p::
   for k, v in ["Ac", "Dc"] {
      DllCall("PowrProf\CallNtPowerInformation", "UInt", SystemPowerPolicy%v%, "Ptr", 0, "UInt", 0, "Ptr", &SYSTEM_POWER_POLICY, "UInt", 232)
      current%v%LidAction := NumGet(SYSTEM_POWER_POLICY, 28, "UInt")
      NumPut(current%v%LidAction = 0 ? prev%v%LidAction : 0, SYSTEM_POWER_POLICY, 28, "UInt")
      DllCall("PowrProf\CallNtPowerInformation", "UInt", SystemPowerPolicy%v%, "Ptr", &SYSTEM_POWER_POLICY, "UInt", 232, "Ptr", 0, "UInt", 0)
   }
   MsgBox, % "Current Lid Ac Action: " . (currentAcLidAction = 0 ? prevAcLidActionName : "PowerActionNone") . "`n"
           . "Current Lid Dc Action: " . (currentDcLidAction = 0 ? prevDcLidActionName : "PowerActionNone")
   Return