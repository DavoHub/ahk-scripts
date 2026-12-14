#Include RapidHotKey.ahk

$^h::RapidHotKey("test""test2""test3", 1,"0.2",1)

test:
	Run, https://mail.google.com/mail/u/0/#inbox
Return

test2:
	Run, https://temp-mail.org/en/
Return

test3:
	Msgbox You pressed H three times rapidly.
Return