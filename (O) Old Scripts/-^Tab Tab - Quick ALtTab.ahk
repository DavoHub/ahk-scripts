$Tab::
KeyWait, Tab
KeyWait, Tab, D, T0.3
    If ErrorLevel = 1
        Send {Tab}
    Else
        Send !{Tab}
Return