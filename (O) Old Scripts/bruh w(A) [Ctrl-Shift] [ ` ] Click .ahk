*`::Click, Down Left
*` Up::Click, Up Left


^`::
;~2 & `::
	bak := ClipboardAll
	Clipboard = ``
	Send ^v
	Clipboard := bak
        return



+`::
	bak := ClipboardAll
	Clipboard = `~
	Send ^v
	Clipboard := bak
        return
