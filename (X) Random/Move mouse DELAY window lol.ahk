SetBatchLines -1

hCursor := DllCall("LoadCursor", "Ptr", 0, "Ptr", IDC_HAND := 32649, "Ptr")

global hPic
Gui Add, Picture, HwndhPic, HICON:*%hCursor% 
Gui Show, w800 h600

DllCall("ShowCursor", "Int", bVisible := false)
OnMessage(0x200, "WM_MOUSEMOVE")

q::DllCall("ShowCursor", "Int", bVisible := !bVisible)

WM_MOUSEMOVE(wParam, lParam, msg, hwnd) {
	fn := Func("moveCursor").Bind(lParam & 0xFFFF, (lParam >> 16) & 0xFFFF)
	SetTimer % fn, -1000
}

moveCursor(x, y) {
	GuiControl Move, % hPic, x%x% y%y%
}

GuiClose:
GuiEscape:
	ExitApp