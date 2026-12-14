;Multiple pastebins
#Persistent

#If GetKeyState("CapsLock", "T")

1::1
1 & c::Copy(1)
1 & v::Paste(1)

2::2
2 & c::Copy(2)
2 & v::Paste(2)

3::3
3 & c::Copy(3)
3 & v::Paste(3)

4::4
4 & c::Copy(4)
4 & v::Paste(4)

5::5
5 & c::Copy(5)
5 & v::Paste(5)

6::6
6 & c::Copy(6)
6 & v::Paste(6)

7::7
7 & c::Copy(7)
7 & v::Paste(7)

8::8
8 & c::Copy(8)
8 & v::Paste(8)

9::9
9 & c::Copy(9)
9 & v::Paste(9)

0::0
0 & c::Copy(0)
0 & v::Paste(0)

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