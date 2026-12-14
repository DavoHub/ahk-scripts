` & 3::ExitApp
`::`
;;;;;;;;;;;;;;;

!1::Window1 := WinActive("A")

!2::Window2 := WinActive("A")

;

` & 1::WinActivate, % "ahk_id" Window1

` & 2::WinActivate, % "ahk_id" Window2






;NOTE: Can add 3 and 4 and infinite more

;tab switcher (AltTab)
;F20::
;  If WinActive("ahk_id " Window1)
;    WinActivate % "ahk_id " Window2
;  Else If WinActive("ahk_id " Window2)
;    WinActivate % "ahk_id " Window3
;  Else If WinActive("ahk_id " Window3)
;    WinActivate % "ahk_id " Window1
;Return