; Parameter #1: Pass 1 instead of 0 to hibernate rather than suspend.
; Parameter #2: Pass 1 instead of 0 to suspend immediately rather than asking each application for permission.
; Parameter #3: Pass 1 instead of 0 to disable all wake events.
;DllCall("PowrProf\SetSuspendState", "int", 0, "int", 0, "int", 0)

hibernate() {
  DllCall("PowrProf\SetSuspendState", "int", 1, "int", 0, "int", 0)
}
suspend() {
 DllCall("PowrProf\SetSuspendState", "int", 0, "int", 0, "int", 0)
}
shutdown() {
  shutdown, 8  ; 
}



#+T::shutdown()