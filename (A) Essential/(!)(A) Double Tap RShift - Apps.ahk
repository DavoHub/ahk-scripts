#SingleInstance force
if !InStr(A_AhkPath, "_UIA.exe") {
	newPath := RegExReplace(A_AhkPath, "\.exe", "U" (32 << A_Is64bitOS) "_UIA.exe")
	Run % StrReplace(DllCall("Kernel32\GetCommandLine", "Str"), A_AhkPath, newPath)
	ExitApp
} 



Gui 1:+AlwaysOnTop -Caption +Owner
Gui 1:Font,s12,Arial bold
Gui 1:Color, FFA500
Gui 1:Add,Text,Center vStatus cBlack,Off
Gui 1:Show,AutoSize Center Hide
Return





;^gui stuff^







CoordMode ToolTip                            ;ToolTip uses screen coords

$~RShift up::                                      ;Hotkey
  Taps++                                     ;  Add 1 to Taps
  SetTimer RShiftClick,-200                    ;  Run tClicks after 200ms (once)
Return                                       ;End code block

#If (Flag=1)     ;If double tap RShift
;;;;;;;;;;; Edge ;;;;;;;;;;;
e:: 
Run microsoft-edge:https://chat.openai.com/
Flag=0
Gui,1:Hide
exit
return


;;;;;;;;;;; Opera ;;;;;;;;;;;
o:: 
Send, #2
Flag=0
Gui,1:Hide
exit
return

;;;;;;;;;;; Brave ;;;;;;;;;;;
b:: 
Run, "C:\Program Files\BraveSoftware\Brave-Browser\Application\brave.exe"
Flag=0
Gui,1:Hide
exit
return

;;;;;;;;;;; PIANO TIME ;;;;;;;;;;;
p:: 
Gui,1:Hide
Flag=0
DetectHiddenWindows, on

Run, -Ahk Apps-\PIANO TIME.ahk

Gui,1:Hide
Flag=0
exit
return






s:: 
MsgBox, Test s
Flag=0
Gui,1:Hide
exit
return

f:: 
MsgBox, Test f
Flag=0
Gui,1:Hide
exit
return











esc::
    Flag=0
    Gui,1:Hide
    exit
    return









`::
1::
2::
3::
4::
5::
6::
7::
8::
9::
0::
-::
=::
[::
]::
\::
`;::
'::
,::
.::
/::
    Send % "+{" A_ThisHotkey "}"     ; send the shift version of the hotkey
    Flag=0
    Gui,1:Hide
Return

#If











#If (Flag=2)        ;If triple tap RShift











#If                                          ;Hotkeys below are not affected

RShiftClick:                                   ;Timer
  If (Taps=2){                               ;  If RShift pressed 2x
    If (Flag=1) or (Flag=2)                  ;    And Flag is 1 (copy) or 2 (paste)   ;=============================
      Flag:=0                                ;      Turn off
    Else                                     ;    Otherwise
      Flag:=1                                ;      Turn on copy mode
  }Else If (Taps=3){                         ;  If RShift pressed 3x
    If (Flag=2)                              ;    And Flag is 2 (paste)
      Flag:=0                                ;      Turn off
    Else                                     ;    Otherwise
      Flag:=2                                ;      Turn on paste mode
  }                                          ;  End If block


  If (Taps>1){                               ;  If RShift pressed more than once
    If (Flag=0) 
	{                           
      ;Mode:="Tab."  
      ;gui,destroy 
      gui,hide 
	}                     
    Else If (Flag=1) 
	{                 
      ;Mode:="Copy."  
      GuiControl ,,Status,% (Double_RShift := true)?"On":"Off"
      Gui % "1:" (Double_RShift?"Show":"Hide"),% "NoActivate x" A_ScreenWidth-85 " y16"
	}                    
    Else If (Flag=2) 
      {
      ;Mode:="Paste."    
      GuiControl ,,Status,% (Triple_RShift := true)?"2":"Off"
      Gui % "1:" (Triple_RShift?"Show":"Hide"),% "NoActivate x" A_ScreenWidth-85 " y16"
       }}



  Taps:=0                                    ;  Reset tap counter
Return                                       ;End code block

TT:                                          ;Timer to turn off ToolTip
  ToolTip                                    ;  Turn off ToolTip
Return










