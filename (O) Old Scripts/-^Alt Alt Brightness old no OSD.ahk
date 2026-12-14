; Variables
Increments 			:= 15 ; < lower for a more granular change, higher for larger jump in brightness 
CurrentBrightness 	:= GetCurrentBrightNess()
return


~Alt::                  ;Hotkey
  KeyWait Alt,T.2       ;  Hold duration check (200ms)
  If !ErrorLevel        ;  Key NOT held (tapped)
    KeyWait Alt,D T.2   ;    2nd press duration check
    If !ErrorLevel      ;    Second tap?
      fAlt2:=1          ;      Activate double-tap flag
Return                  ;End code block
~Alt Up::fAlt2:=0       ;Reset double-tap flag on release

;---------------------------------translate es>en 2 en>es---------------------------------
;increments


#If fAlt2

!up::ChangeBrightness( CurrentBrightness := 100) ; 2 HIGHEST
!down::ChangeBrightness( CurrentBrightness := 0) ; 1 LOWEST


!.::ChangeBrightness( CurrentBrightness := 100 ) ; 2 HIGHEST
!,::ChangeBrightness( CurrentBrightness := 0) ; 1 LOWEST

return






#If

; Functions
ChangeBrightness( ByRef brightness := 50, timeout = 1 )
{
	if ( brightness >= 0 && brightness <= 100 )
	{
		For property in ComObjGet( "winmgmts:\\.\root\WMI" ).ExecQuery( "SELECT * FROM WmiMonitorBrightnessMethods" )
			property.WmiSetBrightness( timeout, brightness )	
	}
 	else if ( brightness > 100 )
 	{
 		brightness := 100
 	}
 	else if ( brightness < 0 )
 	{
 		brightness := 0
 	}
}

GetCurrentBrightNess()
{
	For property in ComObjGet( "winmgmts:\\.\root\WMI" ).ExecQuery( "SELECT * FROM WmiMonitorBrightness" )
		currentBrightness := property.CurrentBrightness	

	return currentBrightness
}