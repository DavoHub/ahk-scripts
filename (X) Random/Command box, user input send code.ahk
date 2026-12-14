#o::
if winactive("Run-Box")
winactivate
else
gosub runbox
return

runbox:
Gui +LastFound +OwnDialogs +AlwaysOnTop
InputBox, ui, Run-Box, ;always on top inputbox
;inputbox, ui, Run-Box
{
if errorlevel = 1
{
	tooltip canceled
	sleep 500
	tooltip
	return
}

else if ui = poop
msgbox, poop


else if ui = edge
Run, edge.exe

}