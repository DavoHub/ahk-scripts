;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;TRANSLATE ALT T - Es to En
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