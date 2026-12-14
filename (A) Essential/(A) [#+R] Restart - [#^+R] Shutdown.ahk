;-----RESTART-----; R
#+r::
Run %comspec% /c "shutdown.exe /r /t 0"
;/r = restart
;/t (time) 0 = wait 0 seconds
return


; Win+Shift+r to restart.
; Win+CTRL+Shift+r to shut down.

;-----SHUT DOWN-----; Y

; Global variable to track confirmation
confirm := false
timeRemaining := 0

#^+r::
if (confirm)
{
    Shutdown, 1  ; Shutdown the computer
}
else
{
    confirm := true
    timeRemaining := 10  ; Set countdown to 10 seconds
    ToolTip, Are you sure? Press Windows+Ctrl+Shift+R again to confirm shutdown.`nTime remaining: %timeRemaining% seconds.
    SetTimer, UpdateCountdown, 1000  ; Start the countdown timer with 1 second intervals
}
return

UpdateCountdown:
timeRemaining--
if (timeRemaining > 0)
{
    ToolTip, Are you sure? Press Windows+Ctrl+Shift+R again to confirm shutdown.`nTime remaining: %timeRemaining% seconds.
}
else
{
    SetTimer, UpdateCountdown, Off  ; Stop the timer
    ToolTip  ; Remove the tooltip
    confirm := false  ; Reset confirmation flag
}
return











/*

#^+R::
Shutdown, 1
return


*/


/*
;-----SLEEP MODE-----; T
; Parameter #1: Pass 1 instead of 0 to hibernate rather than suspend. (Suspend 0 better)
; Parameter #2: Pass 1 instead of 0 to suspend immediately rather than asking each application for permission. (1 better)
; Parameter #3: Pass 1 instead of 0 to disable all wake events.
#+y::
DllCall("PowrProf\SetSuspendState", "Int", 0, "Int", 1, "Int", 0)
return

*/
