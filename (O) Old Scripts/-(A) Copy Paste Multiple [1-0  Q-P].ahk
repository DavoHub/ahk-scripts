;Multiple pastebins
#Persistent

1::1
Capslock & 1::Copy(1)
Capslock & q::Paste(1)

2::2
Capslock & 2::Copy(2)
Capslock & w::Paste(2)

3::3
Capslock & 3::Copy(3)
Capslock & e::Paste(3)

4::4
Capslock & 4::Copy(4)
Capslock & r::Paste(4)

5::5
Capslock & 5::Copy(5)
Capslock & t::Paste(5)

6::6
Capslock & 6::Copy(6)
Capslock & y::Paste(6)

7::7
Capslock & 7::Copy(7)
Capslock & u::Paste(7)

8::8
Capslock & 8::Copy(8)
Capslock & i::Paste(8)

9::9
Capslock & 9::Copy(9)
Capslock & o::Paste(9)

0::0
Capslock & 0::Copy(0)
Capslock & p::Paste(0)

-::-
Capslock & -::Copy(11)
Capslock & [::Paste(11)

=::=
Capslock & =::Copy(12)
Capslock & ]::Paste(12)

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