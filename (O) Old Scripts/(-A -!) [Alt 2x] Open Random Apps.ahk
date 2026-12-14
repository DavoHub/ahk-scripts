~Alt::                  ;Hotkey
  KeyWait Alt,T.2       ;  Hold duration check (200ms)
  If !ErrorLevel        ;  Key NOT held (tapped)
    KeyWait Alt,D T.2   ;    2nd press duration check
    If !ErrorLevel      ;    Second tap?
      fAlt2:=1          ;      Activate double-tap flag
Return                  ;End code block
~Alt Up::fAlt2:=0       ;Reset double-tap flag on release


;;;;;;;;;;;;;;;;;;;;;;;STUFF HERE;;;;;;;;;;;;;;;;;;;;;;;

;---------------------------------gmail 2 tempmail---------------------------------
!g::
Run, https://mail.google.com/mail/u/0/#inbox    ;Normal hotkey action
return


#If fAlt2    		          
!g::
Run, https://temp-mail.org/en/   	    ;Alt x2 hotkey action
return


#If


;---------------------------------roblox 2 avatar characters---------------------------------
!r::
Run, https://web.roblox.com/home
return


#If fAlt2
!r::
Run, www.roblox.com/my/avatar
return

#If


;---------------------------------todo 2 classroom---------------------------------
!x::
Run, https://classroom.google.com/u/1/a/not-turned-in/all
return


#If fAlt2
!x::
Run, https://classroom.google.com/u/1/a/not-turned-in/all\
return



#If


;---------------------------------translate es>en 2 en>es---------------------------------
;en to es
!t::
Send, ^c
Sleep 15
Send, ^c
Send, ^c
Sleep 50
Run, https://translate.google.com/?sl=es&tl=en&text=%clipboard%&op=translate
return


#If fAlt2
;es to en
!t::
Send, ^c
Sleep 15
Send, ^c
Send, ^c
Sleep 50
Run, https://translate.google.com/?sl=en&tl=es&text=%clipboard%&op=translate
return


#If


;---------------------------------Moodle Thingy -2---------------------------------
!m::
Run, https://schoolmoodle.com/schoolmoodle/enrol/index.php?id=2#section-1
return


;---------------------------------Docs 2 New Docs---------------------------------
!D::
Run, https://docs.google.com/document/u/1/?tgif=d
return


#If fAlt2E
!D::
Run, https://doc.new
return


;---------------------------------Open AHK Folder---------------------------------
#+e::
Run, C:\Users\YourName\Desktop\AutoHotKey\(A) Essential


;---------------------------------Thesarus---------------------------------
!s::
sleep 15
Send, ^c
Send, ^c
Send, ^c
sleep 30
Run, https://www.thesaurus.com/browse/%clipboard%
return


