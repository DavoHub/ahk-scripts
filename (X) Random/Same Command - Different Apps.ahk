SetTitleMatchMode 2

GroupAdd Browsers, ahk_exe edge.exe
GroupAdd Browsers, ahk_exe chrome.exe
GroupAdd Browsers, ahk_class MozillaWindowClass
GroupAdd CtrlN, - Notepad
GroupAdd CtrlN, - Paint
GroupAdd CtrlN, - WordPad

return ; End of auto-execute thread

^!F1::Send <#e
#IfWinActive ahk_group Browsers
	^!F1::Send <^t
#IfWinActive ahk_group CtrlN
	^!F1::Send <^n
#IfWinActive