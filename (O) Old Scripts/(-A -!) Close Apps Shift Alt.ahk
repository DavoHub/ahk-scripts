#SingleInstance

;-gmail
!+g::
    Send, ^w
    sleep 50
    Run, https://mail.google.com/mail/u/0/#inbox
return


;-roblox
!+r::
    Send, ^w
    sleep 50
    Run, https://web.roblox.com/home
return


;-todo classroom
!+x::
    Send, ^w
    sleep 50
    Run, https://classroom.google.com/u/1/a/not-turned-in/all
return


;-translate
!+t::
    Sleep 15
    Send, ^c
    Sleep 20
    Send, ^w
    sleep 50
    Run, https://translate.google.com/?sl=es&tl=en&text=%clipboard%&op=translate
return


;-moodle thing
!+m::
    Send, ^w
    sleep 50
    Run, https://schoolmoodle.com/schoolmoodle/enrol/index.php?id=2#section-1
return


;-docs
!+d::
    Send, ^w
    sleep 50
    Run, https://docs.google.com/document/u/1/?tgif=d
return