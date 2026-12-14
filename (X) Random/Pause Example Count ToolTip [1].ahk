counter := 0
SetTimer, count, 100
count:
    ToolTip, % counter++
Return

1::
    Pause
Return