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



;ctrl
#If DllCall("IsWindowVisible", "Ptr",WinExist("ahk_class NativeHWNDHost"))
	Ctrl::WinHide
#If
return



;alt
#If DllCall("IsWindowVisible", "Ptr",WinExist("ahk_class NativeHWNDHost"))
	Alt::WinHide
#If
return



;space
#If DllCall("IsWindowVisible", "Ptr",WinExist("ahk_class NativeHWNDHost"))
	Space::WinHide
#If
return












;#SingleInstance force
;if !InStr(A_AhkPath, "_UIA.exe") {
;	newPath := RegExReplace(A_AhkPath, "\.exe", "U" (32 << A_Is64bitOS) "_UIA.exe")
;	Run % StrReplace(DllCall("Kernel32\GetCommandLine", "Str"), A_AhkPath, newPath)
;	ExitApp
;}