Global lidState
lidWatch := start_LidWatcher()
Sleep, 3000
MsgBox, 64, Lid state, %lidState%
; stop_LidWatcher(lidWatch)

lidStateChange(newstate) {
 If (lidState = "") {
  lidState := newstate
  Return
 } Else lidState := newstate
 Gui, New, +LabelGui, Lid state changed
 Gui, Font, s12
 FormatTime, time,, HH:mm
 Gui, Add, Text, w300 Center, %newstate% at %time%
 Gui, Show
 Try SoundPlay %A_WinDir%\Media\Alarm09.wav
 Return
 GuiClose:
 Gui, Destroy
 SoundBeep, 1500
 Return
}

start_LidWatcher() {
 ; https://www.autohotkey.com/board/topic/92888-lidwatcher-monitor-the-state-of-your-laptop-lid/
 VarSetCapacity(guid, 16) ; GUID_LIDSWITCH_STATE_CHANGE
 Numput(0xBA3E0F4D, guid, 0, "uint"), Numput(0x4094B817, guid, 4, "uint")
 Numput(0x63D5D1A2, guid, 8, "uint"), Numput(0xF3A0E679, guid, 12, "uint")
 r := DllCall("RegisterPowerSettingNotification", "ptr", A_ScriptHwnd, "ptr", &guid, "uint", 0)
 If !r || ErrorLevel { ; MSDN says check GetLastError if the return value was NULL.
  Msgbox % "RegisterPowerSettingNotification failed with error: " (ErrorLevel ? ErrorLevel : A_LastError)
  Return False
 }
 OnMessage(0x218, "WM_POWERBROADCAST")
 Return r
}

stop_LidWatcher(r) {
 DllCall("UnregisterPowerSettingNotification", "ptr", r), OnMessage(0x218, "")
}

WM_POWERBROADCAST(wparam, lparam) {
 Static fx := "lidStateChange"
 If isFunc(fx) && wparam = 0x8013 ; data = 0 = closed ; data = 1 = opened
  %fx%(Numget(lparam+20, 0, "uchar") ? "Opened" : "Closed")
 Return True
}