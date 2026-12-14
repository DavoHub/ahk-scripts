CoordMode, ToolTip, Screen

Loop, 5000
{
  Hotkey, % "~*" GetKeyName(Format("vk{:x}", a_index - 1)), GetText
  Hotkey, % "~*" GetKeyName(Format("sc{:x}", a_index - 1)), GetText
}
  ; "~" keeps the button original function
  ; "*" fires the hotkey even if extra modifiers are being held down

Return

GetText:
  Sleep, 50
  Key := RegExReplace(A_ThisHotkey, "^..")    	; "^.." removes the first 2 characters ("~*") from the returned string
  If StrLen(Key) > 1
    Key := "{" Key "}"
  Text .= Key
  ToolTip, % "" . Key "`n`n" . Text, 0, 0	; X\Y coordinates
Return