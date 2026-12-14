Gui,1:+AlwaysOnTop -Caption +Owner
Gui,1:Font, s12, Arial bold
Gui,1:Color, blue
Gui,1:Add, Text, Center vStatus cWhite, Off
Gui,1:Show, AutoSize Center Hide

HideGUI:
Gui,1:Hide
return

#escape::
  GuiControl ,,Status,% (Toggle:=!Toggle)?"On":"Off"
  Gui % "1:" (Toggle?"Show":"Hide"),% "NoActivate x" A_ScreenWidth-85 " y16"
Return

#if toggle

1::Send {F1}
2::Send {F2}
3::Send {F3}
4::Send {F4}
5::Send {F5}
6::Send {F6}
7::Send {F7}
8::Send {F8}
9::Send {F9}
0::Send {F10}
-::Send {F11}
=::Send {F12}



; F1 | Mute 
VOLUME_MUTE::F1
F1::VOLUME_MUTE

; F2 | Volume Down 
VOLUME_DOWN::F2
F2::VOLUME_DOWN

; F3 | Volume Up
VOLUME_UP::F3
F3::VOLUME_UP

; F4 | Last Song
MEDIA_PREV::F4
F4::MEDIA_PREV

; F5 | Play/Pause
MEDIA_PLAY_PAUSE::F5
F5::MEDIA_PLAY_PAUSE

; F6 | Next song
MEDIA_NEXT::F6
F6::MEDIA_NEXT

; F7 | Brightness Down


; F8 | Brightness Up


; F9 | Search
BROWSER_SEARCH::F9
F9::BROWSER_SEARCH

; F10 | Toggle display mode for multi-screen
<#Tab::
SendInput {F10}
Return
				
; F11 | ???
<^<#F21::
SendInput {F11}
Return

; F12 | System Settings
<#F21::
SendInput {F12}
Return





#if