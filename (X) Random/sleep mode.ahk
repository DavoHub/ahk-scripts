; Parameter #1: Pass 1 instead of 0 to hibernate rather than suspend. (Suspend 0 better)
; Parameter #2: Pass 1 instead of 0 to suspend immediately rather than asking each application for permission. (1 better)
; Parameter #3: Pass 1 instead of 0 to disable all wake events.
#+w::

DllCall("PowrProf\SetSuspendState", "Int", 0, "Int", 1, "Int", 0)

return