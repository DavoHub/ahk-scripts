;!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
;!>>  If Tab as modifier, both scripts must be in same .ahk file  <<!
;!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!



tab & q::tab

#tab::#tab
^tab::^tab
^+tab::Sendinput ^+tab


;- https://www.autohotkey.com/board/topic/146902-typing-using-the-numpad-like-on-old-phones/
;#warn
#NoEnv
SendMode Input
SetWorkingDir %A_ScriptDir%
wa:=a_screenwidth,ha:=a_screenheight,W:=(wa*50)/100,H:=(ha*90)/100

$tab::
p := Morse()
If (p = "0")		;pressed once
    Send, {tab}


If (p = "00")		;pressed twice
{ 
	Send, {alt down} 
	sleep 100 
	Send, {tab} 
	sleep 170
	Send, {alt up}
}

If (p = "000")		;pressed 3 times
{ 
	Send, {alt down} 
	sleep 100 
	Send, {tab} 
	sleep 100 
	Send, {tab} 
	sleep 250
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
	sleep 250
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
	sleep 250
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
	sleep 250
	Send, {alt up}
}
return

;------------
;esc::exitapp
;------------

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













;!!!!!!!!!!!!!!!!!!!!!!!!!
;! \/ (A) Clickpoint \/  !
;!!!!!!!!!!!!!!!!!!!!!!!!!
















