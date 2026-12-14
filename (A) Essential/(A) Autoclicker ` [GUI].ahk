#SingleInstance Force


	SetKeyDelay -1
	SetMouseDelay -1
	SetBatchLines -1


Gui 1:+AlwaysOnTop -Caption +Owner
Gui 1:Font,s12,Arial bold
Gui 1:Color,00FFFF
;Gui 1:Color, red
Gui 1:Add,Text,Center vStatus cBlack,Off
Gui 1:Show,AutoSize Center Hide





toggle = 0
#MaxThreadsPerHotkey 2



/*
`::click down
return
` up::click up
return
*/


/*
~XButton1::
~XButton2::
*/


~^`::
  GuiControl ,,Status,% (Toggle:=!Toggle)?"On":"Off"
  Gui % "1:" (Toggle?"Show":"Hide"),% "NoActivate x" A_ScreenWidth-85 " y16"
;Return


While Toggle {
click
    sleep, 20      ;make 1 for fastest
}
return