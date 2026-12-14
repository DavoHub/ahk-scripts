f1::    ;press f1 once you run script to start a 1 second check
SetTimer, doathing, 1000    ;checks each second the time
Return

doathing:
FormatTime, Timesave, , h:mm tt    ;grab system time
if Timesave = 4:16 PM    ;if this time for stuff in {}
    {

    send {enter}     ;PUT COMMAND HERE FOR THE TIME

    exitapp       ;OPTIONAL
    }
Return