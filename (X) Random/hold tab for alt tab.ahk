    $Tab::
    KeyWait, Tab, T.1       ; wait 100 ms for Tab to release
    if (ErrorLevel = 1)     ; if hold
        Send !{Tab}         ;   Send Alt+Tab
    else                    ; if not hold
        Send {Tab}          ;   Send tab
    KeyWait Tab             ; wait for user to let go of Tab
Return