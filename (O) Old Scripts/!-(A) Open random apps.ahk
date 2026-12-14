;[Ctrl Alt Letter] Open random apps






;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;todo classroom
!x::
Run, https://classroom.google.com/u/1/a/not-turned-in/all
return

!+x::

    Send, ^w
    sleep 100
    Run, https://classroom.google.com/u/1/a/not-turned-in/all
return

^!x::
Run, https://classroom.google.com/u/1/a/not-turned-in/all\
return
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;--;

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;TRANSLATE {Ctrl} ALT T - Es to En
!t::

{
Sleep 15
Send, ^c

Sleep 50

Run, https://translate.google.com/?sl=es&tl=en&text=%clipboard%&op=translate

Return

}

;TRANSLATE CTRL ALT T - En to Es
!^t::

{
Sleep 15
Send, ^c

Sleep 50

Run, https://translate.google.com/?sl=en&tl=es&text=%clipboard%&op=translate

Return

}
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;



;roblox
!R::
Run, www.roblox.com
return

^!R::
Run, www.roblox.com/my/avatar
return

!+r::

    Send, ^w
    sleep 100
    Run, www.roblox.com
return


;Gmail
!G::
Run, https://mail.google.com/mail/u/0/#inbox
return

!+G::

    Send, ^w
    sleep 100
    Run, https://mail.google.com/mail/u/0/#inbox
return



;docs
!D::
Run, https://docs.google.com/document/u/1/?tgif=d
return

!+d::

    Send, ^w
    sleep 100
    Run, https://docs.google.com/document/u/1/?tgif=d
return



;MOODLE thingy 
!m::
Run, https://schoolmoodle.com/schoolmoodle/enrol/index.php?id=2#section-1
return

!+m::

    Send, ^w
    sleep 100
    Run, https://schoolmoodle.com/schoolmoodle/enrol/index.php?id=2#section-1
return



;Move mouse capslock script
!capslock::
Run, C:\Users\YourName\Desktop\AutoHotKey\(R) Roblox\(R)(A) [CpsLck] Mouse Move Arrows.ahk
return


;;;;;;;;;;;;;;folders
#+e::
Run, C:\Users\YourName\Desktop\AutoHotKey\(A) Essential