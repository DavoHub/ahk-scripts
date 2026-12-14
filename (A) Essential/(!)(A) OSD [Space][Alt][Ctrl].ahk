#SingleInstance force
if !InStr(A_AhkPath, "_UIA.exe") {
	newPath := RegExReplace(A_AhkPath, "\.exe", "U" (32 << A_Is64bitOS) "_UIA.exe")
	Run % StrReplace(DllCall("Kernel32\GetCommandLine", "Str"), A_AhkPath, newPath)
	ExitApp
}


;actual script;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;
;#If DllCall("IsWindowVisible", "Ptr",WinExist("ahk_class NativeHWNDHost"))
;	esc::WinHide
;#If
;return
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;



coordmode, mouse

;space/alt/ctrl
#If DllCall("IsWindowVisible", "Ptr",WinExist("ahk_class NativeHWNDHost"))
Space::
Ctrl::
Alt::
	MouseGetPos, x, y
	if (x >= 50 and x <= 558 and y >= 60 and y <= 199)     ;x50 y60, x558 y199
	MouseMove, 47, 54	
	WinHide
	MouseMove, x, y

#If
return


;bottom right corner - MouseMove, 568, 201 





























;alt
;#If DllCall("IsWindowVisible", "Ptr",WinExist("ahk_class NativeHWNDHost"))
;Alt::
;	MouseGetPos, x, y
;	if (x >= 50 and x <= 558 and y >= 60 and y <= 199)     ;x50 y60, x558 y199
;	MouseMove, 558, 200
;	WinHide
;	MouseMove, x, y
;
;#If
;return



;#SingleInstance force
;if !InStr(A_AhkPath, "_UIA.exe") {
;	newPath := RegExReplace(A_AhkPath, "\.exe", "U" (32 << A_Is64bitOS) "_UIA.exe")
;	Run % StrReplace(DllCall("Kernel32\GetCommandLine", "Str"), A_AhkPath, newPath)
;	ExitApp
;}