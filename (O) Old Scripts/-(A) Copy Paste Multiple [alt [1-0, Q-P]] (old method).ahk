;Multiple pastebins
#Persistent


!1::Copy(1)
!q::Paste(1)

!2::Copy(2)
!w::Paste(2)

!3::Copy(3)
!e::Paste(3)

!4::Copy(4)
!r::Paste(4)

!5::Copy(5)
!t::Paste(5)

!6::Copy(6)
!y::Paste(6)

!7::Copy(7)
!u::Paste(7)

!8::Copy(8)
!i::Paste(8)

!9::Copy(9)
!o::Paste(9)

!0::Copy(0)
!p::Paste(0)

!-::Copy(11)
![::Paste(11)

!=::Copy(12)
!]::Paste(12)



Copy(clipboardID)
{
	global ; All variables are global by default
	local oldClipboard := ClipboardAll ; Save the (real) clipboard
	
	Clipboard = ; Erase the clipboard first, or else ClipWait does nothing
	Send ^c
	ClipWait, 2, 1 ; Wait 1s until the clipboard contains any kind of data
	if ErrorLevel 
	{
		Clipboard := oldClipboard ; Restore old (real) clipboard
		return
	}
	
	ClipboardData%clipboardID% := ClipboardAll
	
	Clipboard := oldClipboard ; Restore old (real) clipboard
}

Cut(clipboardID)
{
	global ; All variables are global by default
	local oldClipboard := ClipboardAll ; Save the (real) clipboard
	
	Clipboard = ; Erase the clipboard first, or else ClipWait does nothing
	Send ^x
	ClipWait, 2, 1 ; Wait 1s until the clipboard contains any kind of data
	if ErrorLevel 
	{
		Clipboard := oldClipboard ; Restore old (real) clipboard
		return
	}
	ClipboardData%clipboardID% := ClipboardAll
	
	Clipboard := oldClipboard ; Restore old (real) clipboard
}

Paste(clipboardID)
{
	global
	local oldClipboard := ClipboardAll ; Save the (real) clipboard

	Clipboard := ClipboardData%clipboardID%
	Send ^v

	Clipboard := oldClipboard ; Restore old (real) clipboard
	oldClipboard = 
}