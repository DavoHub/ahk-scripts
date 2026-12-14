/*

left on this:
https://steamcommunity.com/sharedfiles/filedetails/?id=2135220082
240.2 MB


*/


#Persistent
SetTimer, CheckClipboard, 500
return

CheckClipboard:
    ; Get current clipboard contents
    clipboardContents := Clipboard
    
    ; Use RegEx to check if the clipboard contains a path with numbers at the end
    if RegExMatch(clipboardContents, ".*\\(\d+)$", match)
    {
        ; Extract the last numbers and update the clipboard
        Clipboard := match1
        ; Optional: show a tooltip to confirm
        Tooltip, Copied: %Clipboard%
        ; Wait a moment and hide the tooltip
        Sleep, 1000
        Tooltip
    }
return





#IfWinActive ahk_class TMainForm ahk_exe TreeSizeFree.exe 

~RButton::
sleep 550
send, c
sleep 500
send, c
sleep 300

Send, {Enter}
sleep 800

Send, #1
sleep 500
Send, ^l
sleep 300

Send, {Right}
sleep 200
Send, ^+{Left}
sleep 200
send, ^v
sleep 200
Send, {Enter}
return
#IfWinActive



esc::exitapp