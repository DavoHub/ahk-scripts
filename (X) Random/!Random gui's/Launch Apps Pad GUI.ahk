;Menu, Tray, Icon, C:\Users\YourName\Pictures\Icons\Ahk Tesla (TEMP).ico

Menu, Tray, Tip, LaunchPad

TrayTip, LaunchPad

^.::

Gui Color, 94FFFC

Gui +Border

;Gui, Margin w100 h100

Gui, Font, cAA2159 s16 Bold, Verdana

Gui, Add, Text, x150 y10 R2 Center, **LaunchPad**

Gui, Font, c6A8D9D s11 Bold, Verdana

Gui, Add, Radio, x30 y50 vPad9 gcheck, &Balabolka

Gui, Add, Radio, vPad1 gCheck checked, &Calculator

Gui, Add, Radio, vPad2 gCheck, Code Quick&Tester

Gui, Add, Radio, vPad3 gCheck, Control &*Panel

Gui, Add, Radio, vPad4 gcheck, &Excel

Gui, Add, Radio, vPad5 gcheck, &fre:ac

Gui, Add, Radio, vPad6 gcheck, &Google Chrome

;Gui, Add, Radio, vPad7 gcheck, Google &4Drive

Gui, Add, Radio, vPad8 gcheck, &Hangouts

Gui, Add, Radio, vPad10 gcheck, &Internet Explorer

Gui, Add, Radio, vPad11 gcheck, &KeePass

;Gui, Add, Radio, vPad12 gcheck, M&ergeMP3

Gui, Add, Radio, vPad13 gcheck, MP&3Tag

;Gui, Add, Radio, vPad14 gcheck, &Microsoft Picture Manager

Gui, Add, Radio, x300 y50 vPad15 gcheck, &NotePad

Gui, Add, Radio, vPad16 gcheck, NotePad+&+

Gui, Add, Radio, vPad17 gcheck, &.OneNote

Gui, Add, Radio, vPad18 gcheck, Over&Drive

Gui, Add, Radio, vPad19 gcheck, PDF &Split and Merge

Gui, Add, Radio, vPad20 gcheck, &Pushbullet

Gui, Add, Radio, vPad21 gcheck, Q&-Dir

Gui, Add, Radio, vPad22 gcheck, &ReNamer

Gui, Add, Radio, vPad23 gcheck, Si&lhouette

Gui, Add, Radio, vPad0 gCheck, &uTorrent

Gui, Add, Radio, vPad24 gcheck, &VLC Player

;;Gui, Add, Radio, vPad25 gcheck, &7VNC

Gui, Add, Radio, vPad26 gcheck, &Word

Gui, Add, Button, x100 y420 w100 Default, &OK

Gui, Add, Button, x320 y420 w100, &Quit

Gui, Show, AutoSize Center, LaunchPad

Return

check:

Gui Submit, NoHide

loop, 27

{

	GuiControl, font, Opt%A_index%

		if (Opt%A_index% = 1)
idx:=A_index

}

; Gui, font, cAA2159 Bold

; GuiControl, font, Opt%idx%

; GuiControl, focus, Opt%idx%
Return

buttonOK:

Gui, Show

Gui, Submit, NoHide

;Gui, Destroy

If (Pad0)

{

	Gui, Destroy

	SetTitleMatchMode, 2

	IfWinExist, Torrent

		WinActivate 

	Else Run C:\\Users\\shipa\\AppData\\Roaming\\uTorrent\\uTorrent.exe

	;Return 

}
If (Pad1)

{

	Gui, Destroy

	SetTitleMatchMode, 2

	IfWinExist, Calculator 

		WinActivate

	Else Run C:\\Windows\\System32\\Calc.exe

	Return 

}
If (Pad2)

{

	Gui, Destroy

	SetTitleMatchMode, 2

	IfWinExist, CodeQuickTester

		WinActivate 

	Else Run C:\\AutoHotKey\\CodeQuickTester\\CodeQuickTester.ahk

	Return 

}
If (Pad3)

{
Gui, Destroy

	SetTitleMatchMode, 2

	IfWinExist, Control Panel

		WinActivate 

	Else Run C:\\Windows\\System32\\Control.exe

		Return 

}
If (Pad4)

{

	Gui, Destroy 

	SetTitleMatchMode, 2
IfWinExist, Microsoft Excel

		WinActivate 

	Else Run C:\\Program Files\\Microsoft Office\\root\\Office16\\EXCEL.exe

		Return 

}
Return

ButtonExit:

GuiClose:

ButtonQuit:

Gui, Destroy



Return