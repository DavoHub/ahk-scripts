; juho-lee.com/archive

#SingleInstance, Force

SetTitleMatchMode, 2

z:=1

!Enter::

MouseGetPos, x, y
x-=15
y-=32

Gui %z%:Margin ,0,0
Gui %z%:Color,EEAA99,EEAA99 ;first colour refers to GUI second colour refers to gui controls
Gui %z%:+LastFound +AlwaysOnTop +ToolWindow -Caption
Gui %z%:Font,S25
Gui %z%:Add, Text, w10 h30 gMove_GUI, •
Gui %z%:Font,S12, FixedSy
Gui %z%:Add, Edit, x+2 yp+10 cBlack -E0x200 -vScroll w%A_ScreenWidth% h%A_ScreenHeight%, Enter Text Here
WinSet, TransColor, EEAA99
Gui %z%: Show, x%x% y%y% w%A_ScreenWidth% h%A_ScreenHeight%, TypeOnScreen%z%

z++

Return

!NumpadEnter::
GroupAdd, TextGroup, TypeOnScreen ahk_class AutoHotkeyGUI
If WinActive("ahk_class AutoHotkeyGUI")
	GroupActivate, TextGroup, r
else
	WinActivate ahk_class ahk_class AutoHotkeyGUI
return


~ESC::
If WinActive("ahk_class AutoHotkeyGUI")
    WinGetTitle, Title, A
If (InStr(Title, "TypeOnScreen") <> 0)
	WinClose
return

Move_GUI:
PostMessage, 0xA1, 2,,, A 
Return