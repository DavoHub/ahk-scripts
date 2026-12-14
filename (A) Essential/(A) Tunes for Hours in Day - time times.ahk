#Persistent                                           ;Keep running
#SingleInstance Force                                 ;Run only one copy of the script
SetTimer Chime,500                                    ;Run 'Chime' every 500ms


/*
;!t::SoundPlay C:\Windows\Media\Alarm10.wav
^!t::Run, "C:\Windows\Media\"
*/


Chime:                                                ;This is run every 500ms
  If !A_Min && !A_Sec                                 ;  If both are 0 (NOT holding a value, i.e. on the hour)
    Switch A_Hour                                     ;    Use the current hour for the following checks
    {                                                 ;    Block start
      Case 0: SoundPlay C:\Windows\Media\Alarm10.wav  ;      Midnight
      Case 1: SoundPlay C:\Windows\Media\Alarm10.wav  ;       1am
      Case 2: SoundPlay C:\Windows\Media\Alarm10.wav  ;       2am
      Case 3: SoundPlay C:\Windows\Media\Alarm10.wav  ;       3am
      Case 4: SoundPlay C:\Windows\Media\Alarm10.wav  ;       4am 
      Case 5: SoundPlay C:\Windows\Media\Alarm10.wav  ;       5am
      Case 6: SoundPlay C:\Windows\Media\Alarm10.wav  ;       6am
      Case 7: SoundPlay C:\Windows\Media\Alarm10.wav  ;       7am
      Case 8: SoundPlay C:\Windows\Media\Ring06.wav  ;       8am
      Case 9: SoundPlay C:\Windows\Media\Ring10.wav  ;       9am
      Case 10:SoundPlay C:\Windows\Media\Ring03.wav  ;      10am
      Case 11:SoundPlay C:\Windows\Media\Ring04.wav  ;      11am
      Case 12:SoundPlay C:\Windows\Media\Ring08.wav  ;      Noon

      Case 13:SoundPlay C:\Windows\Media\Alarm01.wav  ;       1pm
      Case 14:SoundPlay C:\Windows\Media\Alarm02.wav  ;       2pm
      Case 15:SoundPlay C:\Windows\Media\Alarm03.wav  ;       3pm
      Case 16:SoundPlay C:\Windows\Media\Alarm04.wav  ;       4pm
      Case 17:SoundPlay C:\Windows\Media\Alarm05.wav  ;       5pm
      Case 18:SoundPlay C:\Windows\Media\Alarm06.wav  ;       6pm
      Case 19:SoundPlay C:\Windows\Media\Alarm07.wav  ;       7pm
      Case 20:SoundPlay C:\Windows\Media\Alarm08.wav  ;       8pm
      Case 21:SoundPlay C:\Windows\Media\Alarm09.wav  ;       9pm
      Case 22:SoundPlay C:\Windows\Media\Alarm10.wav  ;      10pm
      Case 23:SoundPlay C:\Windows\Media\Ring01.wav  ;      11pm
    }                                                 ;    Block end
Return                                                ;End code block