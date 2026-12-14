$Tab::
    KeyWait, Tab, T1
    if ErrorLevel {
        Send !^{Tab}
        KeyWait, Tab
        WinWait, Task Switching ahk_exe explorer.exe
        StartTime := A_TickCount
        SetTimer, WatchTab, 10
    } else {
        p := Morse()
If (p = "0")		;pressed once
    Send, {tab}


If (p = "00")		;pressed twice
;    Send, {alt down}{tab}{alt up}
{ 
	Send, {alt down} 
	sleep 100 
	Send, {tab} 
	sleep 200 
	Send, {alt up}
}

If (p = "000")		;pressed 3 times
{ 
	Send, {alt down} 
	sleep 100 
	Send, {tab} 
	sleep 100 
	Send, {tab} 
	sleep 200 
	Send, {alt up}
}


If (p = "0000")		;pressed 4 times
{ 
	Send, {alt down} 
	sleep 100 
	Send, {tab} 
	sleep 100 
	Send, {tab} 
	sleep 100 
	Send, {tab} 
	sleep 200
	Send, {alt up}
}


If (p = "00000")		;pressed 5 times
{ 
	Send, {alt down} 
	sleep 100 
	Send, {tab} 
	sleep 100 
	Send, {tab} 
	sleep 100 
	Send, {tab} 
	sleep 100 
	Send, {tab} 
	sleep 200
	Send, {alt up}
}


If (p = "000000")		;pressed 6 times
{ 
	Send, {alt down} 
	sleep 100 
	Send, {tab} 
	sleep 100 
	Send, {tab} 
	sleep 100 
	Send, {tab} 
	sleep 100 
	Send, {tab} 
	sleep 100 
	Send, {tab} 
	sleep 200
	Send, {alt up}
}
    }
Return


Morse(timeout = 200) { ;
   tout := timeout/1000
   key := RegExReplace(A_ThisHotKey,"[\*\~\$\#\+\!\^]")
   pattern:=""
   Loop {
      t := A_TickCount
      KeyWait %key%
      Pattern .= A_TickCount-t > timeout
      KeyWait %key%,DT%tout%
      If (ErrorLevel)
         Return Pattern
   }
}



WatchTab:
    if WinActive("Task Switching ahk_exe explorer.exe")
    && GetKeyState("Tab", "P") {
            StartTime := A_TickCount
    }
    if !WinActive("Task Switching ahk_exe explorer.exe")
        SetTimer,, Off
    if (A_TickCount - StartTime > 1000) {
        if WinActive("Task Switching ahk_exe explorer.exe")
            Send {Enter}
        SetTimer,, Off
    }
Return