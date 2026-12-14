;**********************************************
;*                                            *
;*                                            *
;*                                            *
;*                                            *
;*                Main program                *
;*                                            *
;*                                            *
;*                                            *
;*                                            *
;**********************************************
$Version:="0.6"

;*************************
;*                       *
;*    AHK environment    *
;*                       *
;*************************
#NoEnv
#NoTrayIcon
#SingleInstance Force
ListLines Off
DetectHiddenWindows Off
    ;-- Note: "Off" is the AutoHotkey default for this command but it is defined
    ;   explicitly here to indicate that this script depends on this setting.

OnExit ExitApp
SetBatchLines 100ms
    ;-- Temporary boost in priority, just to get started.


;***************************
;*                         *
;*    General constants    *
;*                         *
;***************************
;-- Microsoft
LVIR_BOUNDS :=0x0

OLECMDID_PRINT               :=6
OLECMDID_PRINTPREVIEW        :=7
OLECMDID_COPY                :=12
OLECMDID_SELECTALL           :=17
OLECMDID_FIND                :=32

OLECMDEXECOPT_DODEFAULT      :=0
OLECMDEXECOPT_PROMPTUSER     :=1
OLECMDEXECOPT_DONTPROMPTUSER :=2
OLECMDEXECOPT_SHOWHELP       :=3

REFRESH_NORMAL      :=0
;;;;;REFRESH_IFEXPIRED   :=1  ;-- Not currently implemented
;;;;;REFRESH_CONTINUE    :=2  ;-- Internal use.  Do not use
REFRESH_COMPLETELY  :=3

SM_CXVSCROLL :=2

;-- Data constants
;   Note: ANSI to Unicode mapping found here:
;       http://www.unicode.org/Public/MAPPINGS/VENDORS/MICSFT/WindowsBestFit/bestfit1252.txt
;
$GUIDelimiter    :=A_IsUnicode ? Chr(0x0192):Chr(0x83)   ;-- "ƒ"
$FieldDelimiter  :=A_IsUnicode ? Chr(0x2020):Chr(0x86)   ;-- "†"
$RecordDelimiter :=A_IsUnicode ? Chr(0x2021):Chr(0x87)   ;-- "‡"
$iniBorder       :="|"   ; A_IsUnicode ? Chr(0x017D):Chr(0x8E)   ;-- "Ž"
    ;-- Note: The $iniBorder variable can contain any printable character (no
    ;   blank or control characters).  It is used to retain any leading or
    ;   trailing spaces that may exist on an alarm note or on the note list.

;-- Menu
s_Add_MI          :="&Add`tIns"
s_Delete_MI       :="&Delete`tDel"
s_Edit_MI         :="&Edit`tF2"
s_MoveDown_MI     :="Move Down`tAlt+Down"
s_MoveToBottom_MI :="Move to Bottom`tCtrl+Alt+Down"
s_MoveToTop_MI    :="Move to Top`tCtrl+Alt+Up"
s_MoveUp_MI       :="Move Up`tAlt+Up"
s_Sort_MI         :="&Sort`tCtrl+T"
s_SortDesc_MI     :="Sort &Descending`tCtrl+Shift+T"

;***********************
;*                     *
;*    TTS constants    *
;*                     *
;***********************
;[============]
;[  Priority  ]
;[============]
SVPNormal :=0
    ;-- Normal voice.  Text streams spoken by a normal voice are added to the
    ;   end of the voice queue.  A voice with SVPNormal priority cannot
    ;   interrupt another voice.

SVPAlert :=1
    ;-- Alert voice.  Text streams spoken by an alert voice are inserted into
    ;   the voice queue ahead of normal voice streams.  An alert voice will
    ;   interrupt a normal voice, which will resume speaking when the alert
    ;   voice has finished speaking.

SVPOver :=2
    ;-- Over voice.  Text streams spoken by an over voice go into the voice
    ;   queue ahead of normal and alert streams.  An over voice will not
    ;   interrupt, but speaks over (mixes with) the voices of lower priorities.


;[===============]
;[  Speak Flags  ]
;[===============]
SVSFDefault :=0x0
    ;-- Specifies that the default settings should be used. The defaults are:
    ;
    ;     - To speak the given text string synchronously (override with
    ;       SVSFlagsAsync),
    ;
    ;     - Not to purge pending speak requests (override with
    ;       SVSFPurgeBeforeSpeak),
    ;
    ;     - To parse the text as XML only if the first character is a
    ;       left-angle-bracket (override with SVSFIsXML or SVSFIsNotXML),
    ;
    ;     - Not to persist global XML state changes across speak calls (override
    ;       with SVSFPersistXML), and
    ;
    ;     - Not to expand punctuation characters into words (override with
    ;       SVSFNLPSpeakPunc).

SVSFlagsAsync :=0x1
    ;-- Specifies that the Speak call should be asynchronous.  That is, it will
    ;   return immediately after the speak request is queued.

SVSFPurgeBeforeSpeak :=0x2
    ;-- Purges all pending speak requests prior to this speak call.

SVSFIsFilename :=0x4
    ;-- The string passed to the Speak method is a file name rather than text.
    ;   As a result, the string itself is not spoken but rather the file the
    ;   path that points to is spoken.

SVSFIsXML :=0x8
    ;-- The input text will be parsed for XML markup.

SVSFIsNotXML :=0x10  ;-- (16)
    ;-- The input text will not be parsed for XML markup.

SVSFPersistXML :=0x20  ;-- (32)
    ;-- Global state changes in the XML markup will persist across speak calls.

SVSFNLPSpeakPunc :=0x40  ;-- (64)
    ;-- Punctuation characters should be expanded into words (e.g. "This is it."
    ;   would become "This is it period").

;[=======================]
;[  Status.RunningState  ]
;[=======================]
SRSEWaitingToSpeak :=0x0
    ;-- Active but not speaking.  This status can occur under the following
    ;   conditions:
    ;
    ;     - Before the voice has begun speaking
    ;     - The voice has been paused
    ;     - The voice has been interrupted by an Alert voice
    ;
    ;   Note: There is no documented constant name for this status

SRSEDone :=0x1
    ;-- The voice has finished rendering all queued phrases.

SRSEIsSpeaking :=0x2
    ;-- The SpVoice currently claims the audio queue.

SRSETBD2 :=0x3
    ;-- Undocumented.  Haven't figured out for sure what this value represents.
    ;   If it represents SRSEDone|SRSEIsSpeaking (0x1|0x2), then the program
    ;   should wait until it is one status or the other. IOW, do nothing.


;********************
;*                  *
;*    Initialize    *
;*                  *
;********************
;-- Global variables.  Inital values
SplitPath A_ScriptName,,,,$ScriptName
$ConfigFile   :=A_ScriptDir . "\" . $ScriptName . ".ini"
$HelpDir      :=A_ScriptDir . "\Resources\Help"
$IconsDir     :=A_ScriptDir . "\Resources\Icons"
$HelpFile_Font:=$HelpDir . "\Font.html"
$HelpFile_NLE :=$HelpDir . "\NoteListEditor.html"
$HelpFile_TTS :=$HelpDir . "\TextToSpeech.html"
$SoundsDir    :=A_ScriptDir . "\Resources\Sounds"

$BR_Edit:=0
$Enabled:=True
$Reload :=False

$TotalNumberOfAlarms :=20
    ;-- Note:  This value (currently set at 20) can be reduced without any
    ;   harm but cannot be increased without 1) making changes to the following
    ;   static variables, 2) increasing the number of labels in several sections
    ;   of the script to account for the additional alarms, and 3) recalculating
    ;   the X and Y positions of the alarm windows.

;-- AlarmGUIx -  x=1 to %$TotalNumberOfAlarms%
$BRGUI        :=51  ;-- Build Reminder GUI.  Used to Add and Edit reminders.
$RLGUI        :=52  ;-- Reminder List GUI.
$ChooseNoteGUI:=53
$OptionsGUI   :=54
$HelpGUI      :=55

;-- Timer intervals 
$CheckReminderInterval:=1000  ;-- 1000=Once per second
$RLGUIRefreshInterval :=4250  ;-- 1000=Once per second
    ;-- Note: This variable only reflects the interval that the Reminder List
    ;   window is updated without any other actions.  The window is
    ;   automatically updated (without delay) on all significant events.

;-- Misc.
$DefaultNoteList=
   (ltrim join%$GUIDelimiter%
    User-defined Note 01
    User-defined Note 02
    User-defined Note 03
    The following are example notes...
    Mow the lawn!
    Take out the trash!
    Check the JW423 server (San Francisco)
    Today is {$Date$LongDate}.  The time is {$Time$}
    The time is {$Time$}.
    The current month is {$Date$MMMM}.
    It is the {$Date$d}th day of the month.
    The year is {$Date$yyyy}.
   )

$DefaultSnoozeDDL=
   (ltrim join%$GUIDelimiter%
     1 min
     2 min
     3 min
     4 min
     5 min
    10 min
    15 min
    20 min
    30 min
    45 min
     1 hour
     2 hours
     3 hours
     4 hours
     5 hours
     6 hours
     7 hours
     8 hours
     1 day
     1 week
   )

;-- Build Sound File DDL
$SoundFileDDL:=""
Loop %$SoundsDir%\*.*
    $SoundFileDDL.=(StrLen($SoundFileDDL) ? $GUIDelimiter:"") . A_LoopFileName

;[==================]
;[  System metrics  ]
;[==================]
;;;;;SysGet SM_CYCAPTION,4
;;;;;    ;-- Height of a regular size caption area (title bar), in pixels.
;;;;;
;;;;;SysGet SM_CYSMCAPTION,51
;;;;;    ;-- Height of a small caption (title bar), in pixels.
;;;;;
;;;;;SysGet SM_CXBORDER,5
;;;;;    ;-- Width of a window border, in pixels.
;;;;;
;;;;;SysGet SM_CYBORDER,6
;;;;;    ;-- Height of a window border, in pixels.
;;;;;
;;;;;SysGet SM_CYMENU,15
;;;;;    ;-- Height of a single-line menu bar, in pixels.
;;;;;
;;;;;SysGet SM_CXFIXEDFRAME,7
;;;;;    ;-- The width (in pixels) of the horizontal border for fixed window.
;;;;;
;;;;;SysGet SM_CYFIXEDFRAME,8
;;;;;    ;-- The height (in pixels) of the horizontal border for fixed window.
;;;;;
;;;;;SysGet SM_CXSIZEFRAME,32
;;;;;    ;-- The width (in pixels) of the horizontal border for a window that can be
;;;;;    ;   resized.
;;;;;
;;;;;SysGet SM_CYSIZEFRAME,33
;;;;;    ;-- The height (in pixels) of the horizontal border for a window that can be
;;;;;    ;   resized.

SysGet CXVSCROLL,%SM_CXVSCROLL%
    ;-- Width of a vertical scroll bar, in pixels.

;[======================]
;[  Read configuration  ]
;[======================]
gosub ReadConfiguration


;********************
;*                  *
;*    RLGUI menu    *
;*                  *
;********************
;-- File
Menu RLGUI_FileMenu,Add,&Refresh`tF5,       RLGUI_Refresh
Menu RLGUI_FileMenu,Add
Menu RLGUI_FileMenu,Add,&Close`tAlt+F4,     RLGUI_Close

;-- Edit
Menu RLGUI_EditMenu,Add,&Add`tA,            RLGUI_Add
Menu RLGUI_EditMenu,Add,&Delete`tDel,       RLGUI_Delete
Menu RLGUI_EditMenu,Add,&Edit`tE,           RLGUI_Edit
Menu RLGUI_EditMenu,Default,&Edit`tE
Menu RLGUI_EditMenu,Add,&Hold`tH,           RLGUI_Hold
Menu RLGUI_EditMenu,Add,&Start`tS,          RLGUI_Start
Menu RLGUI_EditMenu,Add
Menu RLGUI_EditMenu,Add,Select &All`tCtrl+A,RLGUI_SelectAll

;-- Menu bar
Menu RLGUI_MenuBar,Add,&File,              :RLGUI_FileMenu
;;;;;Menu RLGUI_MenuBar,Add,&Add,                RLGUI_Add
Menu RLGUI_MenuBar,Add,&Edit,              :RLGUI_EditMenu


;*******************
;*                 *
;*    Tray menu    *
;*                 *
;*******************
if A_IsCompiled
    Menu Tray,NoStandard
 else
    Menu Tray,Add

Menu Tray,Add,&Delete All Reminders,DeleteAllReminders
Menu Tray,Add
Menu Tray,Add,&Add Reminder,        BRGUI
if $BR_DefaultTray
    Menu Tray,Default,&Add Reminder

Menu Tray,Add,&View Reminder List,  RLGUI
if $RL_DefaultTray
    Menu Tray,Default,&View Reminder List

Menu Tray,Add
Menu Tray,Add,&Options,             OptionsGUI
Menu Tray,Add,About...,             About
Menu Tray,Add,About AutoHotkey...,  AboutAHK
Menu Tray,Add
Menu Tray,Add,Disable,              EnableDisable
Menu Tray,Add,E&xit,Exit

;-- Tray tooltip
gosub UpdateTrayTooltip

;-- Assign custom icon?
if not A_IsCompiled
    IfExist %$IconsDir%\%$ScriptName%.ico
        Menu Tray,Icon,%$IconsDir%\%$ScriptName%.ico

;-- Note: The tray icon is not shown here.  This step has been moved to the end
;   of the auto-execute section of the script.

;********************
;*                  *
;*    Build GUIs    *
;*                  *
;********************
;[=================]
;[  Reminder List  ]
;[     (RLGUI)     ]
;[=================]
if $Font is Space
    {
    hFont:=0
    $QRFont       :=""
    $QRFontOptions:=""
    }
 else if ($Font="Message")
    {
    hFont:=Fnt_CreateMessageFont()
    $QRFont       :=Fnt_GetMessageFontName()
    $QRFontOptions:="s" . Fnt_GetMessageFontSize()
    }
 else
    {
    hFont:=Fnt_CreateFont($Font,$FontOptions)
    $QRFont       :=$Font
    $QRFontOptions:=Fnt_GetFontOptions(hFont)
    }

;-- Initialize size calculations
Fnt_DialogTemplateUnits2Pixels(hFont,320,0,ReminderListW)
    ;-- Enough space for 80 average characters

;-- GUI options
gui %$RLGUI%:Default

;-- Get hWnd
gui +LastFound
WinGet hRLGUI,ID
GroupAdd $RLGUI_Group,ahk_id %hRLGUI%

;-- GUI options
gui Margin,0,0
gui Menu,RLGUI_MenuBar
gui -DPIScale +Resize -MinimizeBox -MaximizeBox +LabelRLGUI_
    ;-- Note: For some reason, the gui options must be set after the
    ;   "gui Margin" command.  Otherwise, the scrollbars for the ListView object
    ;   are never created.

;-- Set font
gui Font,%$QRFontOptions%,%$QRFont%

;-- GUI objects
gui Add
   ,ListView
   ,% ""
        . "xs y+0 "
        . "w" . ReminderListW . A_Space
        . "r10 "
        . "+AltSubmit "
        . "+BackgroundE8E8FF "
        . "+LV0x20 "                ;-- LVS_EX_FULLROWSELECT
        . "+LV0x4000 "              ;-- LVS_EX_LABELTIP
        . "+NoSortHdr "
        . "hWnd$RLGUI_hLV "
        . "v$RLGUI_ListView "
        . "gRLGUI_ListViewAction "
   ,#|Note|Status

;-- Initialize ListView
Loop %$TotalNumberOfAlarms%
    LV_Add("",A_Index)

;-- Adjust columns
LV_ModifyCol(1,"AutoHdr Integer")
Fnt_DialogTemplateUnits2Pixels(hFont,112,0,ColumnW)
    ;-- Enough space for 28 average characters
LV_ModifyCol(2,ColumnW)
Fnt_DialogTemplateUnits2Pixels(hFont,168,0,ColumnW)
    ;-- Enough space for 42 average characters
LV_ModifyCol(3,ColumnW)

;-- Attach
Attach($RLGUI_hLV,"w h")

;-- Set update timer
SetTimer RLGUI_Update,%$RLGUIRefreshInterval%
gosub RLGUI_Update

;-- Render but don't show
gui Show,AutoSize Hide,%$ScriptName% - Reminder List

;-- If requested, reposition pos, size, etc.
if $RL_SavePos
if $RL_PosX is Integer
    {
    ;-- Restore window position/size
    DetectHiddenWindows On
    WinMove
        ,ahk_id %hRLGUI%
        ,
        ,%$RL_PosX%
        ,%$RL_PosY%
        ,%$RL_PosW%
        ,%$RL_PosH%
        ;-- Note: "gui Show" cannot be used to position/size the window because
        ;   the command's W/H values do not account for the window's borders,
        ;   title bar, and menu bar.

    DetectHiddenWindows Off

    ;-- Column order
    LVM_SetColumnOrder($RLGUI_hLV,$RL_ColumnOrder)

    ;-- Column width
    Loop Parse,$RL_ColumnWidth,`,
        LVM_SetColumnWidth($RLGUI_hLV,A_Index-1,A_LoopField)

    ;-- Scroll to where we were last
    if ($RL_FirstVisibleRow>1)
        {
        LVM_GetItemRect($RLGUI_hLV,0,LVIR_BOUNDS,Dummy1,$RL_Top,Dummy2,$RL_Bottom)
        LVM_Scroll($RLGUI_hLV,0,($RL_FirstVisibleRow-1)*($RL_Bottom-$RL_Top))
        }

    ;-- Select if previously selected
    if $RL_SelectedRow
        LVM_ModifyItem($RLGUI_hLV,$RL_SelectedRow-1,"+Select +Focus")
    }

;[=====================]
;[  Add/Edit Reminder  ]
;[       (BRGUI)       ]
;[=====================]
gui %$BRGUI%:Default
gui +Owner        ;-- No taskbar icon
gui +AlwaysOnTop  ;-- Must-have option
gui -DPIScale +Delimiter%$GUIDelimiter%  +LabelBRGUI_ -MinimizeBox

gui Font,%$QRFontOptions%,%$QRFont%

Fnt_GetDefaultGUIMargins(hFont,MarginX,MarginY)
MarginX :=MarginY
gui Margin,%MarginX%,%MarginY%

;-- Calculate the size of some of the objects
Fnt_DialogTemplateUnits2Pixels(hFont,152,0,NoteW)
    ;-- Enough space for 38 average characters per line

hGraphicButtonFont :=Fnt_CreateFont("Wingdings","s14")
Fnt_GetStringSize(hGraphicButtonFont,"2",GraphicButtonW,GraphicButtonH)
Fnt_DeleteFont(hGraphicButtonFont)
GraphicButtonW+=8
GraphicButtonH+=2

if Fnt_IsFixedPitchFont(hFont)
    PromptW:=Fnt_GetStringWidth(hFont,"Sound File:x")
 else
    PromptW:=Fnt_GetStringWidth(hFont,"Countdown:x")

;;;;;CountdownEditW :=Fnt_GetStringWidth(hFont,"88888888")
CountdownEditW :=Fnt_GetStringWidth(hFont,"8888888")+CXVSCROLL

;-- Objects
gui Add
   ,GroupBox
   ,% ""
        . "xm "
        . "w10 h10 "  ;-- Temporary size.  It will be resized to fit
        . "v$BRGUI_ReminderGB "

gui Add
   ,Text
   ,% ""
        . "xp+" . MarginX . A_Space
        . "yp+" . MarginY*3 . A_Space
        . "w" . PromptW . A_Space
        . "Section "
   ,Note:

gui Add
   ,Edit
   ,% ""
        . "x+0 "
        . "w" . NoteW . A_Space
        . "r5 "
        . "hWnd$BRGUI_hNote "
        . "v$BRGUI_Note "

;-- Collect the size of the Note field
GUIControlGet NotePos,Pos,$BRGUI_Note

;-- If needed, adjust the height of the graphic buttons
if (NotePosH>(GraphicButtonH*2))
    GraphicButtonH:=Round(NotePosH/2)

gui Font
gui Font,s14,Wingdings
gui Add
   ,Button
   ,% ""
        . "x+0 "
        . "w" . GraphicButtonW . A_Space
        . "h" . GraphicButtonH . A_Space
        . "hwnd$BRGUI_hChooseNote "
        . "v$BRGUI_ChooseNote "
        . "gChooseNoteGUI "
   ,2

TTM_AddTooltip($BRGUI_hChooseNote,"Choose a note (F2)")

gui Font
gui Font,s11,Webdings
gui Add
   ,Button
   ,% ""
        . "y+0 wp hp "
        . "hwnd$BRGUI_hTTSButton "
        . "v$BRGUI_TTSButton "
        . "gBRGUI_TTS "
   ,4

TTM_AddTooltip($BRGUI_hTTSButton,"Speak note text")

gui Font
gui Font,%$QRFontOptions%,%$QRFont%
gui Add
   ,Text
   ,% ""
        . "xs "
        . "w" . PromptW+CountdownEditW-(CXVSCROLL+2) . A_Space
        . "Right "
   ,Hours

gui Add
   ,Text
   ,% ""
        . "x+" . CXVSCROLL+2 . A_Space
        . "w" . CountdownEditW-(CXVSCROLL+2) . A_Space
        . "Right "
   ,Min

gui Add
   ,Text
   ,% ""
        . "x+" . CXVSCROLL+2 . A_Space
        . "w" . CountdownEditW-(CXVSCROLL+2) . A_Space
        . "Right "
   ,Sec

gui Add
   ,Text
   ,% ""
        . "xs y+0 "
        . "w" . PromptW . A_Space
   ,Countdown:

gui Add
   ,Edit
   ,% ""
        . "x+0 "
        . "w" . CountdownEditW . A_Space
        . "Right "
        . "v$BRGUI_Hours "
        . "gBRGUI_DateTimeAction "

gui Add
   ,UpDown
   ,Range0-999

gui Add
   ,Edit
   ,% ""
        . "x+0 wp "
        . "Right "
        . "v$BRGUI_Minutes "
        . "gBRGUI_DateTimeAction "

gui Add
   ,UpDown
   ,Range0-999

gui Add
   ,Edit
   ,% ""
        . "x+0 wp "
        . "Right "
        . "v$BRGUI_Seconds "
        . "gBRGUI_DateTimeAction "

gui Add
   ,UpDown
   ,Range0-999
   ,60


gui Add
   ,Button
   ,% ""
        . "x+" . MarginX . A_Space
        . "hp "
        . "gBRGUI_ResetDateTime "
   ,Reset

gui Add
   ,Text
   ,% ""
        . "xs "
        . "w" . PromptW . A_Space
   ,Date/Time:


DateTimeW :=Fnt_GetStringWidth(hFont,"September 88, 8888xxxxxxxx")
if Fnt_IsFixedPitchFont(hFont)
    DateTimeW-=Fnt_GetFontAvgCharWidth(hFont)

gui Add
   ,DateTime
   ,% ""
        . "x+0 "
        . "w" . DateTimeW . A_Space
        . "v$BRGUI_Date "
        . "gBRGUI_DateTimeAction "
   ,MMMM d, yyyy
;;;;;   ,LongDate

gui Add
   ,DateTime
   ,% ""
        . "x+0 "
        . "w" . Fnt_GetStringWidth(hFont,"88:88:88 AMxx")+CXVSCROLL . A_Space
        . "v$BRGUI_Time "
        . "gBRGUI_DateTimeAction "
   ,Time

gui Add
   ,Text
   ,% ""
        . "xs "
        . "w" . PromptW . A_Space
   ,Sound file:

gui Add
   ,DropDownList
   ,% ""
        . "x+0 "
        . "w" . NoteW . A_Space
        . "r9 "
        . "v$BRGUI_SoundFile "
        . "gBRGUI_SoundFileDropDown "
   ,%$SoundFileDDL%

GUIControl ChooseString,$BRGUI_SoundFile,Alarm.wav
    ;-- ##### Note: this default may be (read: should be) set customizable in the future.

gui Font
gui Font,s10,Webdings
gui Add
   ,Button
   ,% ""
        . "x+0 "
        . "w" . GraphicButtonW . A_Space
        . "hp "
        . "hwnd$BRGUI_hSoundFileButton "
        . "v$BRGUI_SoundFileButton "
        . "gBRGUI_SoundFileButton "
   ,4

TTM_AddTooltip($BRGUI_hSoundFileButton,"Play sound file")

gui Font
gui Font,%$QRFontOptions%,%$QRFont%

;-- Resize the group box
GUIControlGet $Group1Pos,Pos,$BRGUI_ReminderGB

GUIControlGet $Group2Pos,Pos,$BRGUI_SoundFileButton
GroupBoxW :=($Group2PosX-$Group1PosX)+$Group2PosW+MarginX
GroupBoxH :=($Group2PosY-$Group1PosY)+$Group2PosH+MarginY+2
GUIControl
    ,Move
    ,$BRGUI_ReminderGB
    ,%  "w" . GroupBoxW . " h" . GroupBoxH

;-- Buttons
ButtonW :=Fnt_GetStringWidth(hFont,"Startxxxxxxx")
gui Add
   ,Button
   ,% ""
        . "xm+" . GroupBoxW-(ButtonW*2)-MarginX . A_Space
        . "y" . GroupBoxH+MarginY*2 . A_Space

        . "w" . ButtonW . A_Space
        . "Default "
        . "v$BRGUI_StartReminderButton "
        . "gBRGUI_StartReminder "
   ,&Start

gui Add
   ,Button
   ,% ""
        . "x+" . MarginX . A_Space
        . "wp hp "
        . "v$BRGUI_HoldReminderButton "
        . "gBRGUI_HoldReminder "
   ,&Hold

;-- Reset to the system default font
gui Font

;-- Render but don't show
gui Show,AutoSize Hide,%A_Space%
    ;-- No title here.  Title is determined on use.

;-- Get window handle
gui +LastFound
WinGet hBRGUI,ID
GroupAdd $BRGUI_Group,ahk_id %hBRGUI%

;[==============]
;[  Alarm GUIs  ]
;[==============]
Fnt_GetDefaultGUIMargins(hFont,MarginX,MarginY)
MarginX :=MarginY

;-- Calculate the size of some of the objects
Fnt_DialogTemplateUnits2Pixels(hFont,184,0,NoteW)
    ;-- Enough for 46 average characters

Fnt_DialogTemplateUnits2Pixels(hFont,44,0,SnoozeW)
    ;-- Enough for 11 average characters

Fnt_GetStringSize(hFont,"Snoozexxx",ButtonW)
if Fnt_IsFixedPitchFont(hFont)
    ButtonW-=Fnt_GetFontAvgCharWidth(hFont)

hGraphicButtonFont :=Fnt_CreateFont("Webdings","s10")
Fnt_GetStringSize(hGraphicButtonFont,"4",GraphicButtonW)
Fnt_DeleteFont(hGraphicButtonFont)
GraphicButtonW+=8

;-- Create GUIs
Loop %$TotalNumberOfAlarms%
    {
    gui %A_Index%:Default

    ;-- Options
    gui -DPIScale +AlwaysOnTop +Delimiter%$GUIDelimiter% +LabelAlarmGUI%A_Index%_ -MinimizeBox
    gui Margin,%MarginX%,%MarginY%

    ;-- Set font
    gui Font,%$QRFontOptions%,%$QRFont%

    ;-- Objects
    gui Add
       ,Text
       ,% ""
            . "w" . NoteW . A_Space
            . "v$AlarmGUI" . A_Index . "_AlarmTime "

    gui Add
       ,Edit
       ,% ""
            . "xm "
            . "w" . NoteW . A_Space
            . "r7 "
            . "v$AlarmGUI" . A_Index . "_Note "

    gui Add
       ,ComboBox
       ,% ""
            . "xm "
            . "y+" . MarginY . A_Space
            . "w" . SnoozeW . A_Space
            . "r9 "
            . "v$AlarmGUI" . A_Index . "_Snooze "
       ,%$SnoozeDDL%

    gui Add
       ,Button
       ,% ""
            . "x+2 "
            . "w" . ButtonW . A_Space
            . "hp "
            . "Default "
            . "v$AlarmGUI" . A_Index . "_SnoozeButton "
            . "gAlarmGUI" . A_Index . "_SnoozeButton "
       ,&Snooze

    gui Font
    gui Font,s10,Webdings
    gui Add
       ,Button
       ,% ""
            . "x+" . MarginX . A_Space
            . "w" . GraphicButtonW . A_Space
            . "hp "
            . "hwnd$AlarmGUI" . A_Index . "_hTTSButton "
            . "v$AlarmGUI" . A_Index . "_TTSButton "
            . "gAlarmGUI" . A_Index . "_TTS "
       ,4

    TTM_AddTooltip($AlarmGUI%A_Index%_hTTSButton,"Speak note text")

    gui Font
    gui Font,%$QRFontOptions%,%$QRFont%
    gui Add
       ,Button
       ,% ""
            . "x+" . MarginX . A_Space
            . "w" . ButtonW . A_Space
            . "hp "
            . "gAlarmGUI" . A_Index . "_Edit "
       ,&Edit

    gui Add
       ,Button
       ,% ""
            . "x"  . (NoteW+MarginX)-ButtonW . A_Space
            . "yp "
            . "w" . ButtonW . A_Space
            . "hp "

            . "gAlarmGUI" . A_Index . "_Close "
       ,&Close

    ;-- Set initial focus
    GUIControl Focus,$AlarmGUI%A_Index%_Snooze

    ;-- Get hWnd
    gui +LastFound
    WinGet hAlarmGUI%A_Index%,ID
    GroupAdd $AlarmGUI_Group,% "ahk_id " . hAlarmGUI%A_Index%

    if (A_Index<11)
        {
        XPos:=A_Index*25
        YPos:=A_Index*25
        }
     else
        {
        XPos:=((A_Index-10)*25)+250
        YPos:=(A_Index-10)*25
        }

    ;-- Render but don't show
    gui Show
       ,Hide x%XPos% y%YPos%
       ,%$ScriptName% Alarm %A_Index%

    ;-- Reset to default font
    gui Font
    }

;[==================]
;[  Global Hotkeys  ]
;[==================]
if $BR_EnableHotKey and $BR_HotKey
    {
    Hotkey %$BR_HotKey%,BRGUI,UseErrorLevel
    if ErrorLevel
        MsgBox
            ,0x10  ;-- 0x10 (Error icon) + 0x0 (OK button)
            ,%$ScriptName% - Create Hotkey Error
            ,Unable to create a global hotkey for the Add Reminder window.
    }

if $RL_EnableHotKey and $RL_HotKey
    {
    Hotkey %$RL_HotKey%,RLGUI,UseErrorLevel
    if ErrorLevel
        MsgBox
            ,0x10  ;-- 0x10 (Error icon) + 0x0 (OK button)
            ,%$ScriptName% - Create Hotkey Error
            ,Unable to create a global hotkey for the Reminder List window.
    }

;[=============================]
;[  Start CheckReminder timer  ]
;[=============================]
SetTimer CheckReminder,%$CheckReminderInterval%

;[===============]
;[  Final tasks  ]
;[===============]
;-- Startup sound
SoundPlay %$SoundsDir%\StartUp.wav  ;,Wait
    ;-- Note: Wait is not used here so-as to allow the auto-execute portion of
    ;   the script to finish quickly.  Without the "wait" option, it is
    ;   possible (although unlikely) for an alarm sound to interfere with the
    ;   completion of this sound.

;-- Show tray menu
;   Note: This step was moved to the bottom so that the user cannot use the icon
;   until the auto-execute section has finished.
Menu Tray,Icon

;-- Set priorty for the application default which includes a small bump
SetBatchLines 20ms
return
;--------------------------------------------------- End of Auto-Execute section



;*******************************************
;*                                         *
;*                                         *
;*                                         *
;*                                         *
;*                Functions                *
;*                                         *
;*                                         *
;*                                         *
;*                                         *
;*******************************************
#include %A_ScriptDir%\_Functions
#include Attach.ahk
#include BLStack.ahk
#include Edit.ahk
#include Fnt.ahk
#include HotkeyGUI.ahk
#include InfoGUI.ahk
#include MoveChildWindow.ahk
#include TTM.ahk
#include TTM_AddTooltip.ahk
#include WinGetPosEx.ahk
#include LVM.ahk
#include LVM_ItemManagerGUI.ahk
#include LVM_MoveItem.ahk
#include LVM_Sort.ahk

;-- Reset to the default
#include %A_ScriptDir%

;------------------------------
;
; Function: CleanupList
;
; Description:
;
;   This function performs the following tasks:
;
;    1) Removes leading and trailing spaces from each item.
;
;    2) Removes all blank (null) items.
;
;    3) Removes duplicate items.
;
;
; Parameters:
;
;   p_List - The list.  List items are delimited by the newline ("`n")
;       character.
;
; Returns:
;
;   The updated list.
;
;-------------------------------------------------------------------------------
CleanupList(p_List)
    {
    ;-- AutoTrim
    p_List=%p_List%

    ;-- Remove leading spaces from each item
    Loop
        {
        StringReplace p_List,p_List,%A_Space%`n,`n,UseErrorLevel
        if (ErrorLevel=0)
            Break
        }

    ;-- Remove trailing spaces from each item
    Loop
        {
        StringReplace p_List,p_List,`n%A_Space%,`n,UseErrorLevel
        if (ErrorLevel=0)
            Break
        }

    ;-- Remove extraneous blank lines
    Loop
        {
        StringReplace p_List,p_List,`n`n,`n,UseErrorLevel
        if (ErrorLevel=0)
            Break
        }

    ;-- Remove leading and trailing blank lines (if they exist)
    if (SubStr(p_List,1,1)="`n")
        StringTrimLeft p_List,p_List,1

    if (SubStr(p_List,0)="`n")
        StringTrimRight p_List,p_List,1

    ;-- Remove duplicates
    l_List:=""
    l_UniqueItems:="`n"
    Loop Parse,p_List,`n
        {
        ;-- Dup?
        if InStr(l_UniqueItems,"`n" . A_LoopField . "`n")
            Continue

        ;-- Add to the unique list
        l_UniqueItems.=A_LoopField . "`n"

        ;-- Add to the list
        l_List.=(StrLen(l_List) ? "`n":"") . A_LoopField
        }

    ;-- Return updated list
    Return l_List
    }


;****************************
;*                          *
;*    Hotkey description    *
;*                          *
;****************************
HotkeyDescription(p_Hotkey)
    {
    if p_Hotkey is Space
        l_Description=None
     else
        {
        l_Description:=p_Hotkey
        StringReplace l_Description,l_Description,~,
        StringReplace l_Description,l_Description,*,
        StringReplace l_Description,l_Description,<,
        StringReplace l_Description,l_Description,>,
        StringReplace l_Description,l_Description,+,Shift +%A_Space%   ;-- This modifier must be done 1st
        StringReplace l_Description,l_Description,^,Ctrl +%A_Space%
        StringReplace l_Description,l_Description,#,Win +%A_Space%
        StringReplace l_Description,l_Description,!,Alt +%A_Space%
        }

    return l_Description
    }


;**************************
;*                        *
;*    FormattedTimeout    *
;*                        *
;**************************
FormattedTimeout(p_Timeout,p_MaxUnits=4)
    {
    ;----------------------
    ;-- Convert timeout to
    ;--    # of seconds
    ;----------------------
    EnvSub p_Timeout,A_Now,Seconds
    if (p_Timeout<1)
        Return "Expired"

    ;-------------------
    ;-- Convert timeout
    ;--  to time units
    ;-------------------
    ;-- Days
    l_Days :=Floor(p_Timeout/86400)
    l_DaysR:=Round(p_Timeout/86400,1)

;;;;;    if (l_DaysR=Round(l_DaysR))
;;;;;        l_DaysR:=Round(l_DaysR)

    if l_Days
        p_Timeout:=p_Timeout-(l_Days*86400)

    ;-- Hours
    l_Hours :=Floor(p_Timeout/3600)
    l_HoursR:=Round(p_Timeout/3600,1)

;;;;;    if (l_HoursR=Round(l_HoursR))
;;;;;        l_HoursR:=Round(l_HoursR)

    if l_Hours
        p_Timeout:=p_Timeout-(l_Hours*3600)

    ;-- Minutes
    l_Minutes :=Floor(p_Timeout/60)
    l_MinutesR:=Round(p_Timeout/60,1)

;;;;;    if (l_MinutesR=Round(l_MinutesR))
;;;;;        l_MinutesR:=Round(l_MinutesR)

    if l_Minutes
        p_Timeout:=p_Timeout-(l_Minutes*60)

    ;-- Seconds
    l_Seconds:=p_Timeout

    ;---------------------
    ;-- Formatted timeout
    ;---------------------
    l_Return   :=""
    l_UnitCount:=0

    ;-- Days
    if l_Days
        {
        l_UnitCount++
        if (l_UnitCount=p_MaxUnits)
            {
            l_Days:=l_DaysR
            if (l_Days=Round(l_Days))  ;-- ends with ".0"
                l_Days:=Round(l_Days)
            }

        l_Return:=l_Return . l_Days . " day"
        if (l_Days<>1)
            l_Return:=l_Return . "s"

        if (p_MaxUnits>l_UnitCount and (l_Hours or l_Minutes or l_Seconds))
            l_Return:=l_Return . ", "
        }

    ;-- Hours
     if (l_Hours
     or (l_Days and (l_Minutes or l_Seconds)))
    and (p_MaxUnits>l_UnitCount)
        {
        l_UnitCount++
        if (l_UnitCount=p_MaxUnits)
            {
            l_Hours:=l_HoursR
            if (l_Hours=Round(l_Hours))  ;-- ends with ".0"
                l_Hours:=Round(l_Hours)
            }

        l_Return:=l_Return . l_Hours . " hour"
        if (l_Hours<>1)
            l_Return:=l_Return . "s"

        if (p_MaxUnits>l_UnitCount and (l_Minutes or l_Seconds))
            l_Return:=l_Return . ", "
        }

    ;-- Minutes
     if  (l_Minutes
     or ((l_Days or l_Hours) and l_Seconds))
    and (p_MaxUnits>l_UnitCount)
        {
        l_UnitCount++
        if (l_UnitCount=p_MaxUnits)
            {
            l_Minutes:=l_MinutesR
            if (l_Minutes=Round(l_Minutes))  ;-- ends with ".0"
                l_Minutes:=Round(l_Minutes)
            }


        l_Return:=l_Return . l_Minutes . " minute"
        if (l_Minutes<>1)
            l_Return:=l_Return . "s"

        if (p_MaxUnits>l_UnitCount) and l_Seconds
            l_Return.=", "
        }

    ;-- Seconds
    if l_Seconds and (p_MaxUnits>l_UnitCount)
        {
        l_Return.=l_Seconds . " second"
        if (l_Seconds<>1)
            l_Return.="s"
        }

    Return l_Return
    }


;**************************
;*                        *
;*    Convert metadata    *
;*                        *
;**************************
ConvertMD(p_String,p_Time="")
    {
    ;[==============]
    ;[  Initialize  ]
    ;[==============]
    l_CurrentStringCaseSense:=A_StringCaseSense
    StringCaseSense On

    ;-- AutoTrim
    p_String=%p_String%

    ;-- If necessary, trim "TTS:" prefix
    if (SubStr(p_String,1,4)="TTS:")
        StringTrimLeft p_String,p_String,4

    ;-- Replace time only format, i.e. {$Time$}, to time in current user's locale
    StringReplace p_String,p_String,{$Time$},{$Time$Time},All

    ;[=============]
    ;[  Date/Time  ]
    ;[=============]
    Loop
        {
        ;-- Search for metadata
        Loop Parse,p_String,{,
            {
            l_Replace:=""
            if (SubStr(A_LoopField,1,6)="$Date$"
            or  SubStr(A_LoopField,1,6)="$Time$")
                if InStr(A_LoopField,"}")
                    {
                    Loop Parse,A_LoopField,}
                        {
                        l_Replace={%A_LoopField%}
                        Break
                        }
                    }

            ;-- Stop parsing when one is found
            if StrLen(l_Replace)
                Break
            }

        ;-- Convert metadata to requested date/time format
        if StrLen(l_Replace)
            {
            l_TimeFormat:=l_Replace
            StringTrimLeft  l_TimeFormat,l_TimeFormat,7  ;-- Identifier
            StringTrimRight l_TimeFormat,l_TimeFormat,1  ;-- Trailing "}"

            ;-- Convert to requested format
            FormatTime l_FTResults,%p_Time%,%l_TimeFormat%

            ;-- Replace metadata with requested information
            StringReplace p_String,p_String,%l_Replace%,%l_FTResults%,All

            ;-- Keep looking
            Continue
            }

        ;-- Stop looking
        Break
        }

    ;-- Housekeeping
    StringCaseSense %l_CurrentStringCaseSense%

    ;-- Return to sender
    Return p_String
    }


;*********************************************
;*                                           *
;*                                           *
;*                                           *
;*                                           *
;*                Subroutines                *
;*                                           *
;*                                           *
;*                                           *
;*                                           *
;*********************************************
;****************************
;*                          *
;*    Read configuration    *
;*                          *
;****************************
ReadConfiguration:

;[====================]
;[  Section: General  ]
;[====================]
iniRead $Font,             %$ConfigFile%,General,Font,%A_Space%
iniRead $FontOptions,      %$ConfigFile%,General,FontOptions,%A_Space%
iniRead $PlayAlarmSound,   %$ConfigFile%,General,PlayAlarmSound,%True%
iniRead $PlayAlarmNagSound,%$ConfigFile%,General,PlayAlarmNagSound,%True%
iniRead $NagInterval,      %$ConfigFile%,General,NagInterval,40

;-------------
;-- Note List
;-------------
iniRead,$NoteList,%$ConfigFile%,General,NoteList,%A_Space%

;-- Restore Note List
if not StrLen($NoteList)
    $NoteList:=$DefaultNoteList
 else
    {
    ;-- Remove border
    $NoteList:=SubStr($NoteList,2,-1)

    ;-- Restore line feed characters
    StringReplace $NoteList,$NoteList,%$FieldDelimiter%,`n,All
    }

;--------------
;-- Snooze DDL
;--------------
iniRead $SnoozeDDL,%$ConfigFile%,General,SnoozeDDL,%A_Space%
if not StrLen($SnoozeDDL)
    $SnoozeDDL:=$DefaultSnoozeDDL

;[==================]
;[  Section: BRGUI  ]
;[==================]
iniRead $BR_DefaultTray, %$ConfigFile%,BRGUI,DefaultTray,%True%
iniRead $BR_EnableHotkey,%$ConfigFile%,BRGUI,EnableHotkey,%True%
iniRead $BR_Hotkey,      %$ConfigFile%,BRGUI,Hotkey,^!R

;[==================]
;[  Section: RLGUI  ]
;[==================]
iniRead $RL_DefaultTray, %$ConfigFile%,RLGUI,DefaultTray,%False%
iniRead $RL_EnableHotkey,%$ConfigFile%,RLGUI,EnableHotkey,%True%
iniRead $RL_Hotkey,      %$ConfigFile%,RLGUI,Hotkey,^#!R
iniRead $RL_SavePos,     %$ConfigFile%,RLGUI,SavePos,%False%

;-- Position and size
iniRead,$RL_PosX,        %$ConfigFile%,RLGUI,PosX,%A_Space%
iniRead $RL_PosY,        %$ConfigFile%,RLGUI,PosY,%A_Space%
iniRead,$RL_PosW,        %$ConfigFile%,RLGUI,PosW,%A_Space%
iniRead,$RL_PosH,        %$ConfigFile%,RLGUI,PosH,%A_Space%

;-- Column order and width
iniRead $RL_ColumnOrder, %$ConfigFile%,RLGUI,ColumnOrder,%A_Space%
iniRead $RL_ColumnWidth, %$ConfigFile%,RLGUI,ColumnWidth,%A_Space%

;-- Last display/selection details
iniRead $RL_FirstVisibleRow,%$ConfigFile%,RLGUI,FirstVisibleRow,%A_Space%
iniRead $RL_SelectedRow,    %$ConfigFile%,RLGUI,SelectedRow,%A_Space%

;[=========================]
;[  Section: TextToSpeech  ]
;[=========================]
iniRead $SpeakOnAlarm,   %$ConfigFile%,TextToSpeech,SpeakOnAlarm,%False%
iniRead $TTSVoice,       %$ConfigFile%,TextToSpeech,Voice,%A_Space%
iniRead $TTSPriority,    %$ConfigFile%,TextToSpeech,Priority,1  ;-- 1=Alert

;[======================]
;[  Section: Reminders  ]
;[======================]
Loop %$TotalNumberOfAlarms%
    {
    ;-- Timestamp
    iniRead
        ,ReminderTS%A_Index%
        ,%$ConfigFile%
        ,Reminders
        ,TimeStamp%A_Index%
        ,0

    ;-- Countdown
    iniRead
        ,ReminderCD%A_Index%
        ,%$ConfigFile%
        ,Reminders
        ,Countdown%A_Index%
        ,%A_Space%

    ;-- Note
    iniRead
        ,ReminderNote%A_Index%
        ,%$ConfigFile%
        ,Reminders
        ,Note%A_Index%
        ,%A_Space%

    ;-- Restore note
    if StrLen(ReminderNote%A_Index%)
        {
        ;-- Remove border
        ReminderNote%A_Index%:=SubStr(ReminderNote%A_Index%,2,-1)

        ;-- Restore line feed characters
        StringReplace
            ,ReminderNote%A_Index%
            ,ReminderNote%A_Index%
            ,%$RecordDelimiter%
            ,`n
            ,All
        }

    ;-- Sound file
    iniRead
        ,ReminderSound%A_Index%
        ,%$ConfigFile%
        ,Reminders
        ,Sound%A_Index%
        ,%A_Space%

    ;-- Mode
    iniRead
        ,ReminderMode%A_Index%
        ,%$ConfigFile%
        ,Reminders
        ,Mode%A_Index%
        ,%A_Space%
    }

;;;;;;[=======================]
;;;;;;[  Section: OptionsGUI  ]
;;;;;;[=======================]
;;;;;iniRead $OptionsGUI_Tab,%$ConfigFile%,OptionsGUI,Tab,%A_Space%
return


;****************************
;*                          *
;*    Save configuration    *
;*                          *
;****************************
SaveConfiguration:

;[====================]
;[  Section: General  ]
;[====================]
iniWrite %$Font%,             %$ConfigFile%,General,Font
iniWrite %$FontOptions%,      %$ConfigFile%,General,FontOptions
iniWrite %$PlayAlarmSound%,   %$ConfigFile%,General,PlayAlarmSound
iniWrite %$PlayAlarmNagSound%,%$ConfigFile%,General,PlayAlarmNagSound
iniWrite %$NagInterval%,      %$ConfigFile%,General,NagInterval

;-------------
;-- Note List
;-------------
;-- Assign to temp
t_NoteList :=$NoteList

;-- Anything to save?
if StrLen(t_NoteList)
    {
    ;-- Convert line feed characters to $FieldDelimiter characters
    StringReplace t_NoteList,t_NoteList,`n,%$FieldDelimiter%,All

    ;-- Add $iniBorder characters to preserve leading and trailing spaces
    t_NoteList:=$iniBorder . t_NoteList . $iniBorder
    }

;-- Save it!
iniWrite %t_NoteList%,      %$ConfigFile%,General,NoteList

;--------------
;-- Snooze DDL
;--------------
iniWrite %$SnoozeDDL%,      %$ConfigFile%,General,SnoozeDDL

;[==================]
;[  Section: BRGUI  ]
;[==================]
iniWrite %$BR_DefaultTray%, %$ConfigFile%,BRGUI,DefaultTray
iniWrite %$BR_EnableHotkey%,%$ConfigFile%,BRGUI,EnableHotkey
iniWrite,%$BR_Hotkey%,      %$ConfigFile%,BRGUI,Hotkey

;[===================]
;[   Section: RLGUI  ]
;[  (Reminder List)  ]
;[===================]
iniWrite %$RL_DefaultTray%, %$ConfigFile%,RLGUI,DefaultTray
iniWrite %$RL_EnableHotkey%,%$ConfigFile%,RLGUI,EnableHotkey
iniWrite %$RL_Hotkey%,      %$ConfigFile%,RLGUI,Hotkey
iniWrite %$RL_SavePos%,     %$ConfigFile%,RLGUI,SavePos

;[=========================]
;[  Section: TextToSpeech  ]
;[=========================]
iniWrite %$SpeakOnAlarm%,   %$ConfigFile%,TextToSpeech,SpeakOnAlarm
iniWrite %$TTSVoice%,       %$ConfigFile%,TextToSpeech,Voice
iniWrite,%$TTSPriority%,    %$ConfigFile%,TextToSpeech,Priority

;[======================]
;[  Section: Reminders  ]
;[======================]
Loop %$TotalNumberOfAlarms%
    {
    ;-- Timestamp
    iniWrite
        ,% ReminderTS%A_Index%
        ,%$ConfigFile%
        ,Reminders
        ,TimeStamp%A_Index%


    ;-- Countdown
    iniWrite
        ,% ReminderCD%A_Index%
        ,%$ConfigFile%
        ,Reminders
        ,Countdown%A_Index%

    ;--------
    ;-- Note
    ;--------
    ;-- Assign to temp
    t_Note:=ReminderNote%A_Index%

    ;-- Anything to save?
    if StrLen(t_Note)
        {
        ;-- Convert line feed characters to $RecordDelimiter characters
        StringReplace t_Note,t_Note,`n,%$RecordDelimiter%,All

        ;-- Add $iniBorder characters to preserve leading and trailing spaces
        t_Note:=$iniBorder . t_Note . $iniBorder
        }

    ;-- Save it!
    iniWrite
        ,%t_Note%
        ,%$ConfigFile%
        ,Reminders
        ,Note%A_Index%


    ;-- Sound file
    iniWrite
        ,% ReminderSound%A_Index%
        ,%$ConfigFile%
        ,Reminders
        ,Sound%A_Index%


    ;-- Mode
    iniWrite
        ,% ReminderMode%A_Index%
        ,%$ConfigFile%
        ,Reminders
        ,Mode%A_Index%
    }

;[=======================]
;[  Section: OptionsGUI  ]
;[=======================]
iniWrite %$OptionsGUI_Tab%,%$ConfigFile%,OptionsGUI,Tab
return


;*****************************
;*                           *
;*    Save RLGUI Pos/Size    *
;*                           *
;*****************************
SaveRLGUIPos:

;[===================]
;[   Section: RLGUI  ]
;[  (Reminder List)  ]
;[===================]
;-- Collect and save the current window position and size
DetectHiddenWindows On
WinGetPos $RL_PosX,$RL_PosY,$RL_PosW,$RL_PosH,ahk_id %hRLGUI%
DetectHiddenWindows Off

iniWrite,%$RL_PosX%,%$ConfigFile%,RLGUI,PosX
iniWrite %$RL_PosY%,%$ConfigFile%,RLGUI,PosY
iniWrite,%$RL_PosW%,%$ConfigFile%,RLGUI,PosW
iniWrite,%$RL_PosH%,%$ConfigFile%,RLGUI,PosH

;-- Column order and width
;   Note: $RL_ColumnOrder contains zero-based column values
$RL_ColumnOrder:=LVM_GetColumnOrder($RLGUI_hLV)
iniWrite %$RL_ColumnOrder%,%$ConfigFile%,RLGUI,ColumnOrder

$RL_ColumnWidth:=""
Loop % LVM_GetColumnCount($RLGUI_hLV)
    $RL_ColumnWidth.=((A_Index>1) ? ",":"") . LVM_GetColumnWidth($RLGUI_hLV,A_Index-1)

iniWrite %$RL_ColumnWidth%,%$ConfigFile%,RLGUI,ColumnWidth

;-- Last display/selection details
$RL_FirstVisibleRow:=LVM_GetTopIndex($RLGUI_hLV)+1
iniWrite %$RL_FirstVisibleRow%,%$ConfigFile%,RLGUI,FirstVisibleRow

$RL_SelectedRow:=0
if $RL_FirstSelectedRow:=LVM_GetNext($RLGUI_hLV,-1)+1
    if LVM_IsItemVisible($RLGUI_hLV,$RL_FirstSelectedRow-1)
        $RL_SelectedRow:=$RL_FirstSelectedRow

iniWrite %$RL_SelectedRow%,%$ConfigFile%,RLGUI,SelectedRow
return


;*****************************
;*                           *
;*    Update Tray Tooltip    *
;*                           *
;*****************************
UpdateTrayTooltip:

;-- Collect statistics
$ActiveReminders:=0
$OnHoldReminders:=0

Loop %$TotalNumberOfAlarms%
    {
    if (ReminderMode%A_Index%="Hold")
        {
        $OnHoldReminders++
        Continue
        }

    if ReminderTS%A_Index%
        {
        $ActiveReminders++
        Continue
        }
    }

;-- Build Tooltip
$Tooltip:=$ScriptName
if $ActiveReminders
    {
    $ToolTip.="`n" . $ActiveReminders . " active reminder"
    if ($ActiveReminders>1)
        $ToolTip.="s"
    }

if $OnHoldReminders
    {
    $ToolTip.="`n" . $OnHoldReminders . " reminder"
    if ($OnHoldReminders>1)
        $ToolTip.="s"

    $ToolTip.=" on hold"
    }

;-- Update Tray tooltip
Menu Tray,Tip,%$ToolTip%
return



;*****************
;*               *
;*    General    *
;*               *
;*****************
Alarm1:
Alarm2:
Alarm3:
Alarm4:
Alarm5:
Alarm6:
Alarm7:
Alarm8:
Alarm9:
Alarm10:
Alarm11:
Alarm12:
Alarm13:
Alarm14:
Alarm15:
Alarm16:
Alarm17:
Alarm18:
Alarm19:
Alarm20:

;-- Collect reminder number
ThisReminder :=SubStr(A_ThisLabel,-1)
if ThisReminder is not Integer
    StringTrimLeft ThisReminder,ThisReminder,1

;-- Set default GUI
gui %ThisReminder%:Default

;-- Update GUI fields
FormatTime AlarmTime,% ReminderTS%ThisReminder%,dddd, MMMM d, yyyy  hh:mm:ss tt

GUIControl,,$AlarmGUI%ThisReminder%_AlarmTime,%AlarmTime%
GUIControl,,$AlarmGUI%ThisReminder%_Note,% ReminderNote%ThisReminder%
GUIControl,,$AlarmGUI%ThisReminder%_Snooze,%$GUIDelimiter%%$SnoozeDDL%

;-- Show but don't steal focus
gui Show,NA

;-- Update RLGUI
SetTimer RLGUI_QuickUpdate,-1

;-- Set nag
gosub SetAlarmNag

;-- Alarm sound
if $PlayAlarmSound
    {
    ;-- Custom alarm sound
    IfExist % ReminderSound%ThisReminder%
        SoundPlay % ReminderSound%ThisReminder%,Wait
     else
        SoundPlay %$SoundsDir%\Alarm.wav,Wait

        ;-- Note: The "Wait" parameter was added to these SoundPlay commands so
        ;   that multiple alarm sounds will not step on each other.
    }

;-- Recollect reminder number
ThisReminder :=SubStr(A_ThisLabel,-1)
if ThisReminder is not Integer
    StringTrimLeft ThisReminder,ThisReminder,1
    ;-- Note: These statements are necessary because this routine can be
    ;   interrupted while the alarm sound is played (previous statement).  The
    ;   routine that interrupts this statement can reset the commonly used
    ;   "ThisReminder" global variable.

;-- Bounce if Alarm window is already closed
IfWinNotExist % "ahk_id " . hAlarmGUI%ThisReminder%
    return
    ;-- Note: This test was added because it's possible to close the alarm
    ;   window while the alarm sound is playing but before the TTS engine has
    ;   begun to speak.  Without this test, the TTS engine would speak without
    ;   a means of stopping it.

;-- Text to speech?
t_Note :=ReminderNote%ThisReminder%
t_Note=%t_Note%  ;-- AutoTrim
if ($SpeakOnAlarm or SubStr(t_Note,1,4)="TTS:")
    gosub AlarmGUI%ThisReminder%_TTS

return


EnableDisable:
if (A_ThisMenuItem="Enable")
    SetTimer EnableQR,250
 else
    SetTimer DisableQR,250

;-- Note: Timers are used here to allow queued timers (namely CheckReminder) to
;   complete before continuing.

return


EnableQR:
SetTimer %A_ThisLabel%,Off

$Enabled:=True
Menu Tray,Icon,%$IconsDir%\%$ScriptName%.ico
Menu Tray,Rename,Enable,Disable
SetTimer CheckReminder,%$CheckReminderInterval%
gosub CheckReminder
return


DisableQR:
SetTimer %A_ThisLabel%,Off
SetTimer CheckReminder,Off

;-- Enable RLGUI (May have been disabled by the BRGUI routine)
gui %$RLGUI%:-Disabled

;-- Hide all windows
IfWinExist ahk_id %hRLGUI%
    {
    SetTimer RLGUI_Update,Off
    gui %$RLGUI%:Hide
    }

IfWinExist ahk_id %hBRGUI%
    gui %$BRGUI%:Hide

Loop %$TotalNumberOfAlarms%
    IfWinExist % "ahk_id " . hAlarmGUI%A_Index%
        gui %A_Index%:Hide

gosub SetAlarmNag
Menu Tray,Icon,%$IconsDir%\%$ScriptName%_Disabled.ico
Menu Tray,Rename,Disable,Enable

;-- Set flag
$Enabled:=False
return


CheckReminder:
Loop %$TotalNumberOfAlarms%
    {
    if (ReminderMode%A_Index%="Hold")
        Continue

    if ReminderTS%A_Index%
        if (A_Now>=ReminderTS%A_Index%)
            {
            ;-- Alarm already showing?
            IfWinExist % "ahk_id " . hAlarmGUI%A_Index%
                Continue

            gosub Alarm%A_Index%
            }
    }

return


SetAlarmNag:
if not $Enabled
    return

IfWinExist ahk_group $AlarmGUI_Group
    {
    if $PlayAlarmNagSound
        {
        SetTimer PlayAlarmNag,% $NagInterval*1000
        SetTimer AlarmIcon,1000
        }
    }
 else
    {
    SetTimer PlayAlarmNag,Off
    SetTimer AlarmIcon,Off
    gosub AlarmIcon2
    }

return


PlayAlarmNag:
outputdebug Subroutine: %A_ThisLabel%
SoundPlay %$SoundsDir%\AlarmNag.wav,Wait
return


AlarmIcon:
Menu Tray,Icon,%$IconsDir%\%$ScriptName%_Alarm.ico  ;-- Alarm icon
SetTimer AlarmIcon2,500
return


AlarmIcon2:
SetTimer %A_ThisLabel%,Off
Menu Tray,Icon,%$IconsDir%\%$ScriptName%.ico        ;-- Standard icon
return


DeleteAllReminders:

;-- Get confirmation if there is anything to delete
Loop %$TotalNumberOfAlarms%
    if ReminderTS%A_Index%
        {
        MsgBox
            ,0x40031
                ;-- 0x40000 (AOT) + 0x30 ("!" icon) + 0x1 (OK/Cancel buttons)
            ,%$ScriptName% - Confirm Delete
            ,All reminders will be deleted.  Press OK to proceed.  %A_Space%

        IfMsgBox Cancel
            return

        ;-- Skip the rest
        Break
        }

;-- Delete 'em
ReminderDeleted :=False
Loop %$TotalNumberOfAlarms%
    {
    ;-- Reminder set?
    if not ReminderTS%A_Index%
        Continue

    ;-- Alarm window showing?
    IfWinExist % "ahk_id " . hAlarmGUI%A_Index%
        gui %A_Index%:Hide

    ;-- Reset all Reminder fields
    ReminderDeleted       :=True
    ReminderTS%A_Index%   :=0
    ReminderCD%A_Index%   :=""
    ReminderNote%A_Index% :=""
    ReminderSound%A_Index%:=""
    ReminderMode%A_Index% :=""
    }

;-- Inform and bounce if nothing to delete
if not ReminderDeleted
    {
    MsgBox
        ,0x40030  ;-- 0x40000 (AOT) + 0x30 ("!" icon) + 0x0 (OK button)
        ,%$ScriptName%
        ,There are no reminders to delete.  %A_Space%

    return
    }

;-- Update RLGUI
SetTimer RLGUI_QuickUpdate,-1

;-- Housekeeping
gosub SetAlarmNag
gosub UpdateTrayTooltip
gosub SaveConfiguration
SoundPlay %$SoundsDir%\ReminderDelete.wav,Wait
return


;***************
;*             *
;*    About    *
;*             *
;***************
About:
InfoGUI(0                                                   ;-- Owner
    ,"`n    " . $ScriptName . "    `nv" . $Version . "`n"   ;-- Text
    ,"About"                                                ;-- Title
    ,""                                                     ;-- GUI options
    ,"Text"                                                 ;-- Object type
    ,"+Center cAqua"                                        ;-- Object options
    ,"Black"                                                ;-- Background color
    ,"Arial"                                                ;-- Font
    ,"s14 bold")                                            ;-- Font options

return


AboutAHK:
$Message:="This "
$Message.=A_IsCompiled ? "program is using...":"script is using..."
$Message.="`nAutoHotkey v"
$Message.=A_AHKVersion . "," . A_Space
$Message.=(A_PtrSize=8 ? "64-bit":"32-bit") . A_Space
$Message.=A_IsUnicode ? "Unicode":"ANSI"

MsgBox
    ,0x40040  ;-- 0x40000 (AOT) + 0x40 (Info icon) + 0x0 (OK button)
    ,About AutoHotkey
    ,%$Message%

return


;**************
;*            *
;*    Exit    *
;*            *
;**************
Exit:
ExitApp
return


;*****************
;*               *
;*    ExitApp    *
;*               *
;*****************
;-------------------------------------------------------------------------------
;
;   Programming note:
;
;   Because of the "OnExit ExitApp" command at the beginning of the script, this
;   routine is run every time the script ends.  This INCLUDES when the script is
;   reloaded.
;
ExitApp:

;-- Save position and size of RLGUI
gosub SaveRLGUIPos

;-- Release Alarm SpVoice instances (if any)
Loop %$TotalNumberOfAlarms%
    if IsObject(SpVoice%A_Index%)
        SpVoice%A_Index%:=""

;-- Release SpVoice instance used by BRGUI
if IsObject($BRGUI_SpVoice)
    $BRGUI_SpVoice:=""

;-- Release SpVoice instance used by OptionsGUI
if IsObject($OptionsGUI_SpVoice)
    $OptionsGUI_SpVoice:=""

;-- Shut it down
ExitApp
return


;*****************************
;*                           *
;*                           *
;*        Subroutines        *
;*         (AlarmGUI)        *
;*                           *
;*                           *
;*****************************
AlarmGUI1_SnoozeButton:
AlarmGUI2_SnoozeButton:
AlarmGUI3_SnoozeButton:
AlarmGUI4_SnoozeButton:
AlarmGUI5_SnoozeButton:
AlarmGUI6_SnoozeButton:
AlarmGUI7_SnoozeButton:
AlarmGUI8_SnoozeButton:
AlarmGUI9_SnoozeButton:
AlarmGUI10_SnoozeButton:
AlarmGUI11_SnoozeButton:
AlarmGUI12_SnoozeButton:
AlarmGUI13_SnoozeButton:
AlarmGUI14_SnoozeButton:
AlarmGUI15_SnoozeButton:
AlarmGUI16_SnoozeButton:
AlarmGUI17_SnoozeButton:
AlarmGUI18_SnoozeButton:
AlarmGUI19_SnoozeButton:
AlarmGUI20_SnoozeButton:

;-- Collect form values
gui Submit,NoHide

;-- Initialize
SnoozeFactor :=""
SnoozeTime   :=""
SnoozeHour   :=True
SnoozeMinute :=True
SnoozeHH     :=""
SnoozeMM     :=""
SnoozeSS     :=""

;-- Clock time? (contains ":", "a", or "p" but not "da")
 if (InStr($AlarmGUI%A_GUI%_Snooze,":")
 or  InStr($AlarmGUI%A_GUI%_Snooze,"a")
 or  InStr($AlarmGUI%A_GUI%_Snooze,"p"))
and (Instr($AlarmGUI%A_GUI%_Snooze,"da")=0)
    {
    Loop Parse,$AlarmGUI%A_GUI%_Snooze
        {
        if A_LoopField is Space
            Continue

        if (A_LoopField=":")
            {
            SnoozeHour:=False
            Continue
            }

        if (A_LoopField=".")
            {
            SnoozeHour  :=False
            SnoozeMinute:=False
            Continue
            }
            
        if A_LoopField is Integer
            {
            if SnoozeHour
                SnoozeHH.=A_LoopField
             else
                if SnoozeMinute
                    SnoozeMM.=A_LoopField
                 else
                    SnoozeSS.=A_LoopField

            Continue
            }

        if (A_LoopField="p")
            {
            ;-- If necessary, convert HH to 24hour
            if SnoozeHH is Integer
                if SnoozeHH between 01 and 11
                    SnoozeHH+=12
            }
         else 
            {
            if (A_LoopField="a")
                {
                if SnoozeHH=12  ;-- Numeric test
                    SnoozeHH:="00"
                }
            }
                        
        Break  ;-- We're done here
        }

    ;-- If possible, shrink to remove any extraneous leading zeros
    if SnoozeHH is Integer
        SnoozeHH+=0

    if SnoozeMM is Integer
        SnoozeMM+=0

    if SnoozeSS is Integer
        SnoozeSS+=0

    ;-- If necessary, initialize SnoozeXX variables
    if SnoozeHH is Space
        SnoozeHH:="00"
    
    if SnoozeMM is Space
        SnoozeMM:="00"

    if SnoozeSS is space
        SnoozeSS:="00"

    ;-- Zero pad/repad if necessary
    if (StrLen(SnoozeHH)=1)
        SnoozeHH:="0" . SnoozeHH

    if (StrLen(SnoozeMM)=1)
        SnoozeMM:="0" . SnoozeMM

    if (StrLen(SnoozeSS)=1)
        SnoozeSS:="0" . SnoozeSS

    ;-- Bounce if any invalid value found
    ValidSnooze:=False
    if SnoozeHH is Integer
        if SnoozeHH between 00 and 23
            if SnoozeMM is Integer
                if SnoozeMM between 00 and 59
                    if SnoozeSS is Integer
                        if SnoozeSS between 00 and 59
                            ValidSnooze:=True

    if not ValidSnooze
        return

    ;-- Build new time stamp
    ReminderTS%A_GUI%:=SubStr(A_Now,1,8) . SnoozeHH . SnoozeMM . SnoozeSS

    ;-- If the time stamp is earlier than now, add 1 day
    if (ReminderTS%A_GUI%<A_Now)
        EnvAdd ReminderTS%A_GUI%,1,Days        
    }
 else
    {
    ;-- Parse for a snooze time.  This looks for any number followed by any
    ;   letter.  Spaces are ignored.
    ;
    ;   Letter conversion:
    ;
    ;       s=seconds
    ;       m=minutes
    ;       h=hours,
    ;       d=days
    ;       w=weeks
    ;       {none or any other character}=minutes
    ;
    Loop Parse,$AlarmGUI%A_GUI%_Snooze
        {
        if A_LoopField is Space
            Continue
    
        if A_LoopField is Number
            {
            SnoozeTime.=A_LoopField
            Continue
            }
    
        if (A_LoopField=".")
            {
            SnoozeTime.=A_LoopField
            Continue
            }
    
        SnoozeFactor:=A_LoopField
        Break
        }
    
    ;-- Bounce if extracted value is not number
    if SnoozeTime is not Number
        return
    
    ReminderTS%A_GUI%:=A_Now
    if (SnoozeFactor="s")
        EnvAdd ReminderTS%A_GUI%,SnoozeTime,Seconds
     else
        if (SnoozeFactor="h")
            EnvAdd ReminderTS%A_GUI%,SnoozeTime,Hours
         else
            if (SnoozeFactor="d")
                EnvAdd ReminderTS%A_GUI%,SnoozeTime,Days
             else
                if (SnoozeFactor="w")
                    EnvAdd ReminderTS%A_GUI%,SnoozeTime*7,Days
                 else
                    EnvAdd ReminderTS%A_GUI%,SnoozeTime,Minutes
    }

;-- Update Note
ReminderNote%A_GUI%:=$AlarmGUI%A_GUI%_Note

;-- If necessary, stop TTS playback
gosub AlarmGUI%A_GUI%_TTS_Stop

;-- Build formatted timeout time
$Timeout:=FormattedTimeout(ReminderTS%A_GUI%,2)

;-- Show tooltip?
if (Instr($GUIDelimiter . $SnoozeDDL . $GUIDelimiter,$GUIDelimiter . $AlarmGUI%A_GUI%_Snooze . $GUIDelimiter)=0)  ;-- Not selected from the snooze DDL
    if $Timeout Contains hour,day  ;-- 1 hour or more
        {
        ToolTip Alarm will expire in %$Timeout%,0,0,%A_GUI%
        hTT:=TTM_GetAutoHotkeyTooltip("ID","Alarm will expire in")
        TTM_DisableVisualStyles(hTT)
        TTM_SetMargin(hTT,20,20,20,20)
        TTM_Update(hTT)
        SetTimer AlarmGUI%A_GUI%_ToolTipOff,5500
        }

;-- Hide window
gui Hide

;-- Update RLGUI
SetTimer RLGUI_QuickUpdate,-1

;-- Housekeeping
gosub SetAlarmNag
gosub SaveConfiguration
SoundPlay %$SoundsDir%\ReminderStart.wav,Wait
return


;*********************
;*                   *
;*    ToolTip Off    *
;*     (AlarmGUI)    *
;*                   *
;*********************
AlarmGUI1_ToolTipOff:
AlarmGUI2_ToolTipOff:
AlarmGUI3_ToolTipOff:
AlarmGUI4_ToolTipOff:
AlarmGUI5_ToolTipOff:
AlarmGUI6_ToolTipOff:
AlarmGUI7_ToolTipOff:
AlarmGUI8_ToolTipOff:
AlarmGUI9_ToolTipOff:
AlarmGUI10_ToolTipOff:
AlarmGUI11_ToolTipOff:
AlarmGUI12_ToolTipOff:
AlarmGUI13_ToolTipOff:
AlarmGUI14_ToolTipOff:
AlarmGUI15_ToolTipOff:
AlarmGUI16_ToolTipOff:
AlarmGUI17_ToolTipOff:
AlarmGUI18_ToolTipOff:
AlarmGUI19_ToolTipOff:
AlarmGUI20_ToolTipOff:
SetTimer %A_ThisLabel%,Off

;-- Collect Tooltip number
ThisTooltip :=SubStr(A_ThisLabel,9,2)
if ThisAlarm is not Integer
    StringTrimRight ThisTooltip,ThisTooltip,1

;-- Turn off tooltip
ToolTip,,,,%ThisTooltip%
return


;************************
;*                      *
;*    Text-To-Speech    *
;*      (AlarmGUI)      *
;*                      *
;************************
AlarmGUI1_TTS:
AlarmGUI2_TTS:
AlarmGUI3_TTS:
AlarmGUI4_TTS:
AlarmGUI5_TTS:
AlarmGUI6_TTS:
AlarmGUI7_TTS:
AlarmGUI8_TTS:
AlarmGUI9_TTS:
AlarmGUI10_TTS:
AlarmGUI11_TTS:
AlarmGUI12_TTS:
AlarmGUI13_TTS:
AlarmGUI14_TTS:
AlarmGUI15_TTS:
AlarmGUI16_TTS:
AlarmGUI17_TTS:
AlarmGUI18_TTS:
AlarmGUI19_TTS:
AlarmGUI20_TTS:
Critical
    ;-- Since this routine is used by both a button and as a subroutine call,
    ;   "Critical" is used to keep the routine from stepping on itself.

;-- Collect alarm number
ThisAlarm :=SubStr(A_ThisLabel,9,2)
if ThisAlarm is not Integer
    StringTrimRight ThisAlarm,ThisAlarm,1

;-- If necessary, create SpVoice instance
if not IsObject(SpVoice%ThisAlarm%)
    {
    SpVoice%ThisAlarm%:=ComObjCreate("SAPI.SpVoice")

    ;-- Get default voice?
    if $TTSVoice is Space
        $TTSVoice:=SpVoice%ThisAlarm%.Voice.GetAttribute("Name")

    ;-- Set Voice and priority
    SpVoice%ThisAlarm%.Voice:=SpVoice%ThisAlarm%.GetVoices("Name=" . $TTSVoice).Item(0)
    SpVoice%ThisAlarm%.Priority:=$TTSPriority
    }

;-- Collect Note
GUIControlGet $AlarmGUI%ThisAlarm%_Note,%ThisAlarm%:,$AlarmGUI%ThisAlarm%_Note

;-- Bounce if note is empty
if $AlarmGUI%ThisAlarm%_Note is Space
    return

;-- If playing, stop play
if (SpVoice%ThisAlarm%.Status.RunningState<>SRSEDone)
    {
    gosub AlarmGUI%ThisAlarm%_TTS_Stop
    return
    }

;-- Change button label
GUIControl,%ThisAlarm%:,$AlarmGUI%ThisAlarm%_TTSButton,<

;-- Speak!
SpVoice%ThisAlarm%.Speak(ConvertMD($AlarmGUI%ThisAlarm%_Note),SVSFlagsAsync|SVSFPurgeBeforeSpeak)
    ;-- Not sure if the SVSFPurgeBeforeSpeak flag provides any value here.

;-- Monitor speech stream
SetTimer AlarmGUI%ThisAlarm%_TTS_Monitor,200
return


AlarmGUI1_TTS_Monitor:
AlarmGUI2_TTS_Monitor:
AlarmGUI3_TTS_Monitor:
AlarmGUI4_TTS_Monitor:
AlarmGUI5_TTS_Monitor:
AlarmGUI6_TTS_Monitor:
AlarmGUI7_TTS_Monitor:
AlarmGUI8_TTS_Monitor:
AlarmGUI9_TTS_Monitor:
AlarmGUI10_TTS_Monitor:
AlarmGUI11_TTS_Monitor:
AlarmGUI12_TTS_Monitor:
AlarmGUI13_TTS_Monitor:
AlarmGUI14_TTS_Monitor:
AlarmGUI15_TTS_Monitor:
AlarmGUI16_TTS_Monitor:
AlarmGUI17_TTS_Monitor:
AlarmGUI18_TTS_Monitor:
AlarmGUI19_TTS_Monitor:
AlarmGUI20_TTS_Monitor:

;-- Collect alarm number
ThisAlarm :=SubStr(A_ThisLabel,9,2)
if ThisAlarm is not Integer
    StringTrimRight ThisAlarm,ThisAlarm,1

;-- Bounce if voice is active (speaking, paused, or interrupted)
if (SpVoice%ThisAlarm%.Status.RunningState<>SRSEDone)
    return

;-- Stop timer
SetTimer AlarmGUI%ThisAlarm%_TTS_Monitor,Off

;-- Reset button label
GUIControl,%ThisAlarm%:,$AlarmGUI%ThisAlarm%_TTSButton,4
return


AlarmGUI1_TTS_Stop:
AlarmGUI2_TTS_Stop:
AlarmGUI3_TTS_Stop:
AlarmGUI4_TTS_Stop:
AlarmGUI5_TTS_Stop:
AlarmGUI6_TTS_Stop:
AlarmGUI7_TTS_Stop:
AlarmGUI8_TTS_Stop:
AlarmGUI9_TTS_Stop:
AlarmGUI10_TTS_Stop:
AlarmGUI11_TTS_Stop:
AlarmGUI12_TTS_Stop:
AlarmGUI13_TTS_Stop:
AlarmGUI14_TTS_Stop:
AlarmGUI15_TTS_Stop:
AlarmGUI16_TTS_Stop:
AlarmGUI17_TTS_Stop:
AlarmGUI18_TTS_Stop:
AlarmGUI19_TTS_Stop:
AlarmGUI20_TTS_Stop:

;-- Collect alarm number
ThisAlarm :=SubStr(A_ThisLabel,9,2)
if ThisAlarm is not Integer
    StringTrimRight ThisAlarm,ThisAlarm,1

;-- Bounce if SpVoice instance doesn't exist
if not SpVoice%ThisAlarm%
    return

;-- Bounce if stream has already ended
if (SpVoice%ThisAlarm%.Status.RunningState=SRSEDone)
    return

;-- Stop monitor timer
SetTimer AlarmGUI%ThisAlarm%_TTS_Monitor,Off
    ;-- Note: This timer may not be running

;-- Stop stream
SpVoice%ThisAlarm%.Speak("",SVSFlagsAsync|SVSFPurgeBeforeSpeak)
    ;-- Send empty string with SVSFPurgeBeforeSpeak flag to stop playback

;-- Reset button label
GUIControl,%ThisAlarm%:,$AlarmGUI%ThisAlarm%_TTSButton,4
return


;********************
;*                  *
;*       Edit       *
;*    (AlarmGUI)    *
;*                  *
;********************
AlarmGUI1_Edit:
AlarmGUI2_Edit:
AlarmGUI3_Edit:
AlarmGUI4_Edit:
AlarmGUI5_Edit:
AlarmGUI6_Edit:
AlarmGUI7_Edit:
AlarmGUI8_Edit:
AlarmGUI9_Edit:
AlarmGUI10_Edit:
AlarmGUI11_Edit:
AlarmGUI12_Edit:
AlarmGUI13_Edit:
AlarmGUI14_Edit:
AlarmGUI15_Edit:
AlarmGUI16_Edit:
AlarmGUI17_Edit:
AlarmGUI18_Edit:
AlarmGUI19_Edit:
AlarmGUI20_Edit:

;-- Collect form values
gui Submit,NoHide

;-- Error/Bounce if the BRGUI window is already showing
IfWinExist ahk_id %hBRGUI%
    {
;;;;;    WinActivate
    SoundPlay *16  ;-- System error sound
    return
    }

;-- Update Note
ReminderNote%A_GUI%:=$AlarmGUI%A_GUI%_Note
    ;-- Note: This will save any changes to the note that may have been made
    ;   before the "Edit" button was pressed.

;-- Hold current alarm
ReminderMode%A_GUI%:="Hold"

;-- If necessary, stop TTS playback
gosub AlarmGUI%A_GUI%_TTS_Stop

;-- Reset focus before hiding
GUIControl Focus,$AlarmGUI%A_GUI%_Snooze

;-- Hide window
gui Hide

;-- Update RLGUI
SetTimer RLGUI_QuickUpdate,-1

;-- Housekeeping
gosub SetAlarmNag
gosub UpdateTrayTooltip
gosub SaveConfiguration
SoundPlay %$SoundsDir%\ReminderHold.wav,Wait

;-- Begin Edit
$BR_Edit:=A_GUI
gosub BRGUI
return



;****************************
;*                          *
;*    Turn off Reminder,    *
;*      Hide Alarm GUI      *
;*        (AlarmGUI)        *
;*                          *
;****************************
AlarmGUI1_Close:
AlarmGUI2_Close:
AlarmGUI3_Close:
AlarmGUI4_Close:
AlarmGUI5_Close:
AlarmGUI6_Close:
AlarmGUI7_Close:
AlarmGUI8_Close:
AlarmGUI9_Close:
AlarmGUI10_Close:
AlarmGUI11_Close:
AlarmGUI12_Close:
AlarmGUI13_Close:
AlarmGUI14_Close:
AlarmGUI15_Close:
AlarmGUI16_Close:
AlarmGUI17_Close:
AlarmGUI18_Close:
AlarmGUI19_Close:
AlarmGUI20_Close:

;-- If necessary, stop TTS playback
gosub AlarmGUI%A_GUI%_TTS_Stop

;-- Reset reminder fields
ReminderTS%A_GUI%   :=0
ReminderCD%A_GUI%   :=""
ReminderNote%A_GUI% :=""
ReminderSound%A_GUI%:=""
ReminderMode%A_GUI% :=""

;-- Reset focus before hiding
GUIControl Focus,$AlarmGUI%A_GUI%_Snooze

;-- Hide window
gui Hide

;-- Update RLGUI
SetTimer RLGUI_QuickUpdate,-1

;-- Housekeeping
gosub SetAlarmNag
gosub UpdateTrayTooltip
gosub SaveConfiguration
return


;***********************
;*                     *
;*                     *
;*        BRGUI        *
;*                     *
;*                     *
;***********************
BRGUI:

;-- Set default GUI
gui %$BRGUI%:Default

;[=================]
;[  Edit Reminder  ]
;[=================]
;-- Edit mode?
if $BR_Edit
    {
    ;-- Already showing?
    IfWinExist ahk_id %hBRGUI%
        {
        WinActivate
        SoundPlay *16  ;-- System error sound
        return
        }

    ;-- Disable RLGUI
    gui %$RLGUI%:+Disabled

    ;-- Set default values
    gosub BRGUI_ResetDateTime

    ;-- Note
    GUIControl ,,$BRGUI_Note,% ReminderNote%$BR_Edit%

    ;-- Countdown
    if ReminderCD%$BR_Edit% is not Space
        {
        StringSplit $Countdown,ReminderCD%$BR_Edit%,`,
        if $Countdown1 is Number
            GUIControl ,,$BRGUI_Hours,%$Countdown1%

        if $Countdown2 is Number
            GUIControl ,,$BRGUI_Minutes,%$Countdown2%

        if $Countdown3 is Number
            GUIControl ,,$BRGUI_Seconds,%$Countdown3%
        }
     else
        {
        ;-- Date/Time
        GUIControl,,$BRGUI_Date,% ReminderTS%$BR_Edit%
        GUIControl,,$BRGUI_Time,% ReminderTS%$BR_Edit%
        }

    ;-- Sound
    SplitPath ReminderSound%$BR_Edit%,$FileName
    GUIControl ChooseString,$BRGUI_SoundFile,%$FileName%

    ;----------------------------
    ;-- Update window attributes
    ;----------------------------
    gosub BRGUI_DateTimeAction
    GUIControl Focus,$BRGUI_Note

    ;-- Note field: Select All
    Edit_SelectAll($BRGUI_hNote)

    ;-----------
    ;-- Show it
    ;-----------
    gui Show,,%$ScriptName% - Edit Reminder
    return
    }

;[================]
;[  Add Reminder  ]
;[================]
;-- Already showing?
IfWinExist ahk_id %hBRGUI%
    {
    WinActivate
    return
    }

;-- Any Reminders available?
ReminderAvailable :=False
Loop %$TotalNumberOfAlarms%
    if not ReminderTS%A_Index%
        {
        ReminderAvailable:=True
        Break
        }

if not ReminderAvailable
    {
    MsgBox
        ,0x40010    ;-- 0x40000 (AOT) + 0x10 (Error icon) + 0x0 (OK button)
        ,%$ScriptName% Error
        ,All reminders have been used. Try again later.  %A_Space%

    return
    }

;-- Disable RLGUI
gui %$RLGUI%:+Disabled

;-- Update window attributes
gosub BRGUI_ResetDateTime
gosub BRGUI_DateTimeAction

;;;;;;-- Default Note value?
;;;;;GUIControlGet $BRGUI_Note,,$BRGUI_Note
;;;;;if $BRGUI_Note is Space
;;;;;    GUIControl,,$BRGUI_Note,{Press F2 to select from a list of Notes}

;-- Note field: Select All
Edit_SelectAll($BRGUI_hNote)

;-- Set focus
GUIControl Focus,$BRGUI_Note

;-- Show GUI
gui Show,,%$ScriptName% - Add Reminder
return


;*****************************
;*                           *
;*    Test Text-To-Speech    *
;*          (BRGUI)          *
;*                           *
;*****************************
BRGUI_TTS:

;-- Collect form values
gui Submit,NoHide

;-- Bounce if note is empty
if $BRGUI_Note is Space
    return

;-- If necessary, create SpVoice instance
if not $BRGUI_SpVoice
    {
    $BRGUI_SpVoice:=ComObjCreate("SAPI.SpVoice")

    ;-- Get default voice?
    if $TTSVoice is Space
        $TTSVoice:=$BRGUI_SpVoice.Voice.GetAttribute("Name")

    ;-- Set Voice and priority
    $BRGUI_SpVoice.Voice:=$BRGUI_SpVoice.GetVoices("Name=" . $TTSVoice).Item(0)
    $BRGUI_SpVoice.Priority:=$TTSPriority
    }

;-- If playing, stop play
if ($BRGUI_SpVoice.Status.RunningState<>SRSEDone)
    {
    gosub BRGUI_TTS_Stop
    return
    }

;-- Change button label
GUIControl,,$BRGUI_TTSButton,<

;-- Speak!
$BRGUI_SpVoice.Speak(ConvertMD($BRGUI_Note),SVSFlagsAsync|SVSFPurgeBeforeSpeak)
    ;-- Not sure if the SVSFPurgeBeforeSpeak flag provides any value here

;-- Set Playback timer
SetTimer BRGUI_TTS_Monitor,200
return


BRGUI_TTS_Monitor:

;-- Bounce if voice is active (speaking, paused, or interrupted)
if ($BRGUI_SpVoice.Status.RunningState<>SRSEDone)
    return

;-- Stop timer
SetTimer %A_ThisLabel%,Off

;-- Set default GUI
gui %$BRGUI%:Default

;-- Reset button label
GUIControl,,$BRGUI_TTSButton,4
return


BRGUI_TTS_Stop:

;-- Bounce if SpVoice instance doesn't exist
if not $BRGUI_SpVoice
    return

;-- Bounce if stream has already ended
if ($BRGUI_SpVoice.Status.RunningState=SRSEDone)
    return

;-- Stop monitor timer
SetTimer BRGUI_TTS_Monitor,Off
    ;-- Note: This timer may not be running

;-- Stop stream
$BRGUI_SpVoice.Speak("",SVSFlagsAsync|SVSFPurgeBeforeSpeak)
    ;-- Send empty string with SVSFPurgeBeforeSpeak flag to stop playback

;-- Reset button label
GUIControl,,$BRGUI_TTSButton,4
return


;*************************
;*                       *
;*    Play sound file    *
;*        (BRGUI)        *
;*                       *
;*************************
BRGUI_SoundFileButton:
BRGUI_SoundFileDropDown:

;-- Collect form values
gui Submit,NoHide

;-- Stop currently-playing sound file (if any)
gosub BRGUI_SoundFile_StopPlay
if A_ThisLabel contains Button
    if $ButtonLabel=<  ;-- "<" = Stop button
        return

;-- Sound file exists?
IfNotExist % $SoundsDir . "\" . $BRGUI_SoundFile
    {
    gui +OwnDialogs
    MsgBox
        ,0x10  ;-- 0x10 (Error icon) + 0x0 (OK button)
        ,File Not Found
        ,The sound file was not found.  Request stopped.

    return
    }

;-- Play sound.  Use independent thread.
SetTimer BRGUI_SoundFile_Play,0
return


BRGUI_SoundFile_Play:

;-- Turn off timer
SetTimer %A_ThisLabel%,Off

;-- Change button label
GUIControl,%$BRGUI%:,$BRGUI_SoundFileButton,<

;-- Play sound file.  Wait until finished.
SoundPlay % $SoundsDir . "\" . $BRGUI_SoundFile,Wait

;-- Reset button label
GUIControl,%$BRGUI%:,$BRGUI_SoundFileButton,4
return


BRGUI_SoundFile_StopPlay:

;-- Get current button label
GUIControlGet $ButtonLabel,,$BRGUI_SoundFileButton

;--Stop playback
SoundPlay ThisFileDoesNotExist.xyz
    ;-- Programming note: This command does nothing if a sound file is not
    ;   playing.  However, if a sound file is playing, this command will stop
    ;   playback and will allow BRGUI_SoundFile_Play routine to continue after
    ;   the Soundplay..Wait statement.

return


;*************************
;*                       *
;*    DateTime Action    *
;*        (BRGUI)        *
;*                       *
;*************************
BRGUI_DateTimeAction:

gui Submit,NoHide

ValidCountdown :=False
if $BRGUI_Hours is Number
    if ($BRGUI_Hours>0)
        ValidCountdown:=True

if $BRGUI_Minutes is Number
    if ($BRGUI_Minutes>0)
        ValidCountdown:=True

if $BRGUI_Seconds is Number
    if ($BRGUI_Seconds>0)
        ValidCountdown:=True

if ValidCountdown
    {
    GUIControl Disable,$BRGUI_Date
    GUIControl Disable,$BRGUI_Time
    GUIControl Enable ,$BRGUI_StartReminderButton
    GUIControl Enable ,$BRGUI_HoldReminderButton
    }
 else
    {
    GUIControl,Enable,$BRGUI_Date
    GUIControl,Enable,$BRGUI_Time
    $BRGUI_DateTime:=SubStr($BRGUI_Date,1,8) . SubStr($BRGUI_Time,9)
    if ($BRGUI_DateTime>A_Now)
        {
        GUIControl Enable,$BRGUI_StartReminderButton
        GUIControl Enable,$BRGUI_HoldReminderButton
        }
     else
        {
        GUIControl Disable,$BRGUI_StartReminderButton
        GUIControl Disable,$BRGUI_HoldReminderButton
        }
    }

return


;************************
;*                      *
;*    Reset DateTime    *
;*        (BRGUI)       *
;*                      *
;************************
BRGUI_ResetDateTime:
GUIControl,,$BRGUI_Hours,0
GUIControl,,$BRGUI_Minutes,0
GUIControl,,$BRGUI_Seconds,0
GUIControl,,$BRGUI_Date,%A_Now%
GUIControl,,$BRGUI_Time,%A_Now%
return


;************************
;*                      *
;*    Start Reminder    *
;*        (BRGUI)       *
;*                      *
;************************
BRGUI_StartReminder:

;-- Attach any messages to the current GUI
gui +OwnDialogs

;-- Collect form variables
gui Submit,NoHide

;[========================]
;[  Confirm "very large"  ]
;[    countdown values    ]
;[========================]
if $BRGUI_Seconds is Number
    if ($BRGUI_Seconds>199)
        {
        MsgBox
            ,0x31   ;-- 0x30 ("!" icon) + 0x1 (OK/Cancel buttons)
            ,Confirm Very Large Countdown Period,
               (ltrim join`s
                The number of seconds entered (%$BRGUI_Seconds%) is very
                large.  Press OK to accept.  %A_Space%
               )

        IfMsgBox Cancel
            return
        }

if $BRGUI_Minutes is Number
    if ($BRGUI_Minutes>199)
        {
        MsgBox
            ,0x31   ;-- 0x30 ("!" icon) + 0x1 (OK/Cancel buttons)
            ,Confirm Very Large Countdown Period,
               (ltrim join`s
                The number of minutes entered (%$BRGUI_Minutes%) is very
                large.  Press OK to accept.  %A_Space%
               )

        IfMsgBox Cancel
            return
        }

if $BRGUI_Hours is Number
    if ($BRGUI_Hours>99)
        {
        MsgBox
            ,0x31   ;-- 0x30 ("!" icon) + 0x1 (OK/Cancel buttons)
            ,Confirm Very Large Countdown Period,
               (ltrim join`s
                The number of hours entered (%$BRGUI_Hours%) is very
                large.  Press OK to accept.  %A_Space%
               )

        IfMsgBox Cancel
            return
        }

;[=============]
;[  Countdown  ]
;[=============]
Countdown :=0
if $BRGUI_Hours is Number
    if ($BRGUI_Hours>0)
        Countdown+=$BRGUI_Hours*3600

if $BRGUI_Minutes is Number
    if ($BRGUI_Minutes>0)
        Countdown+=$BRGUI_Minutes*60

if $BRGUI_Seconds is Number
    if ($BRGUI_Seconds>0)
        Countdown+=$BRGUI_Seconds

;[=============]
;[  Date/Time  ]
;[=============]
$BRGUI_DateTime:=SubStr($BRGUI_Date,1,8) . SubStr($BRGUI_Time,9)
if (Countdown=0 and $BRGUI_DateTime<A_Now)
    return

;[==========================]
;[  Start/Restart reminder  ]
;[==========================]
Loop %$TotalNumberOfAlarms%
    {
    if $BR_Edit
        {
        if ($BR_Edit<>A_Index)
            Continue
        }
     else
        {
        ;-- Hold mode?
        if (ReminderMode%A_Index%="Hold")
            Continue

        ;-- Not available
        if ReminderTS%A_Index%
            Continue
        }

    ;-- Update Reminder
    if Countdown
        {
        ReminderTS%A_Index%:=A_Now
        EnvAdd ReminderTS%A_Index%,Countdown,Seconds
        }
     else
        ReminderTS%A_Index%:=$BRGUI_DateTime

    ReminderCD%A_Index%   :=""
    ReminderNote%A_Index% :=$BRGUI_Note
    ReminderSound%A_Index%:=$SoundsDir . "\" . $BRGUI_SoundFile
    ReminderMode%A_Index% :=""

;;;;;    ;-- Save index
;;;;;    ThisReminder:=A_Index
            ;-- Can't remember why this variable was set here. Commented out for
            ;   now.

    ;-- We're done
    Break
    }

;-- Update RLGUI
SetTimer RLGUI_QuickUpdate,-1

;-- Housekeeping
gosub UpdateTrayTooltip
gosub SaveConfiguration
gosub BRGUI_Hide
SoundPlay %$SoundsDir%\ReminderStart.wav,Wait
return


;***********************
;*                     *
;*    Hold Reminder    *
;*       (BRGUI)       *
;*                     *
;***********************
BRGUI_HoldReminder:
gui Submit,NoHide

;[=============]
;[  Countdown  ]
;[=============]
Countdown :=0
if $BRGUI_Seconds is Number
    Countdown:=$BRGUI_Seconds

if $BRGUI_Minutes is Number
    Countdown:=Countdown+($BRGUI_Minutes*60)

if $BRGUI_Hours is Number
    Countdown:=Countdown+($BRGUI_Hours*3600)

;[=============]
;[  Date/Time  ]
;[=============]
$BRGUI_DateTime:=SubStr($BRGUI_Date,1,8) . SubStr($BRGUI_Time,9)
if (Countdown=0 and $BRGUI_DateTime<A_Now)
    return

;[===========]
;[  Hold it  ]
;[===========]
Loop %$TotalNumberOfAlarms%
    {
    if $BR_Edit
        {
        if ($BR_Edit<>A_Index)
            Continue
        }
     else
        {
        ;-- Hold mode?
        if (ReminderMode%A_Index%="Hold")
            Continue

        ;-- Not available
        if ReminderTS%A_Index%
            Continue
        }

    ReminderTS%A_Index%:=$BRGUI_DateTime
    ReminderCD%A_Index%:=""

    ;-- Countdown
    if Countdown
        ReminderCD%A_Index%:=$BRGUI_Hours
            . ","
            . $BRGUI_Minutes
            . ","
            . $BRGUI_Seconds

    ReminderNote%A_Index% :=$BRGUI_Note
    ReminderSound%A_Index%:=$SoundsDir . "\" . $BRGUI_SoundFile
    ReminderMode%A_Index% :="Hold"

    ;-- We're done
    Break
    }

;-- Update RLGUI
SetTimer RLGUI_QuickUpdate,-1

;-- Housekeeping
gosub UpdateTrayTooltip
gosub SaveConfiguration
gosub BRGUI_Hide
SoundPlay %$SoundsDir%\ReminderHold.wav,Wait
return


;**********************
;*                    *
;*    Shut it down    *
;*       (BRGUI)      *
;*                    *
;**********************
BRGUI_Escape:
BRGUI_Close:
BRGUI_Hide:

;-- If necessary, stop TTS and/or sound file playback
gosub BRGUI_TTS_Stop
gosub BRGUI_SoundFile_StopPlay

;-- Reset $BR_Edit
$BR_Edit:=0

;-- Enable RLGUI
gui %$RLGUI%:-Disabled

;-- Hide window
gui Hide
return


;***********************
;*                     *
;*                     *
;*        RLGUI        *
;*                     *
;*                     *
;***********************
RLGUI:

;-- Already showing?
IfWinExist ahk_id %hRLGUI%
    {
    WinActivate
    return
    }

SetTimer RLGUI_Update,%$RLGUIRefreshInterval%
gosub RLGUI_Update

;-- Show GUI
gui %$RLGUI%:Show
return

;**********************
;*                    *
;*    Context menu    *
;*       (RLGUI)      *
;*                    *
;**********************
RLGUI_ContextMenu:
;-- Set GUI default
gui %$RLGUI%:Default

;-- ListView object?
if (A_GUIControl="$RLGUI_ListView")
    Menu RLGUI_EditMenu,Show,%A_GuiX%,%A_GuiY%

return


;*************************
;*                       *
;*    ListView Action    *
;*        (RLGUI)        *
;*                       *
;*************************
RLGUI_ListViewAction:

;-- Doubleclick?
if (A_GUIEvent="DoubleClick")
    gosub RLGUI_Edit

return


;*****************
;*               *
;*     Update    *
;*    (RLGUI)    *
;*               *
;*****************
RLGUI_Refresh:
SetTimer RLGUI_QuickUpdate,-1
return


RLGUI_QuickUpdate:

;-- Bounce if RLGUI window is not showing
IfWinNotExist ahk_id %hRLGUI%
    return


RLGUI_Update:

;-- Set GUI default
gui %$RLGUI%:Default
;;;;;gui %$RLGUI%:ListView,$RLGUI_ListView

;-- Redraw off
GUIControl %$RLGUI%:-Redraw,$RLGUI_ListView

;-- Update
Loop %$TotalNumberOfAlarms%
    {
    ;-- Build Status column
    $Status:=""
    if (ReminderMode%A_Index%="Hold")
        {
        if ReminderCD%A_Index% is not Space
            {
            $FormattedCD:=""
            StringSplit $Countdown,ReminderCD%A_Index%,`,

            $Countdown1=%$Countdown1%  ;-- AutoTrim
            if $Countdown1 is Number
                {
                if ($Countdown1>0)
                    {
                    $FormattedCD:=$Countdown1 . " hour"
                    if ($Countdown1>1)
                        $FormattedCD.="s"
                    }
                }

            $Countdown2=%$Countdown2%  ;-- AutoTrim
            if $Countdown2 is Number
                {
                if ($Countdown2>0)
                    {
                    $FormattedCD.=(StrLen($FormattedCD) ? ", ":"")
                        . $Countdown2 . " minute"

                    if ($Countdown2>1)
                        $FormattedCD.="s"
                    }
                }

            $Countdown3=%$Countdown3%  ;-- AutoTrim
            if $Countdown3 is Number
                {
                if ($Countdown3>0)
                    {
                    $FormattedCD.=(StrLen($FormattedCD) ? ", ":"")
                        . $Countdown3 . " second"

                    if ($Countdown3>1)
                        $FormattedCD.="s"
                    }
                }

            $Status:="Hold.  Countdown set to " . $FormattedCD
            }
         else
            {
            FormatTime
                ,$FormattedTS
                ,% ReminderTS%A_Index%
                ,MMMM d, yyyy  hh:mm:ss tt

            $Status :="Hold.  Reminder set for: " . $FormattedTS
            }
        }
     else
        {
        if ReminderTS%A_Index%
            {
            $Timeout:=FormattedTimeout(ReminderTS%A_Index%,3)
            if ($Timeout="Expired")
                $Status:=$Timeout
             else
                $Status:="Active.  Expires in " . $Timeout
            }
        }

    ;-- Update row
    LV_Modify(A_Index,"",A_Index,ReminderNote%A_Index%,$Status)
    }

;-- Redraw On
GUIControl %$RLGUI%:+Redraw,$RLGUI_ListView
return



;**********************
;*                    *
;*    Add Reminder    *
;*      (RLGUI)       *
;*                    *
;**********************
RLGUI_Add:
gosub BRGUI
return

;*****************
;*               *
;*     Delete    *
;*    (RLGUI)    *
;*               *
;*****************
RLGUI_Delete:

;-- Set GUI Default
gui %$RLGUI%:Default

;-- Check selected row(s)
ThisReminder  :=0
ReminderCount :=0
Loop % LV_GetCount("Selected")
    {
    ThisReminder:=LV_GetNext(ThisReminder)
    if ReminderTS%ThisReminder%
        ReminderCount++
    }

;-- Bounce if there is nothing to delete
if not ReminderCount
    {
    SoundPlay *16  ;-- System error sound
    return
    }

;-- Confirm
$Message:=ReminderCount . " reminder"
if (ReminderCount>1)
    $Message.="s"

$Message.=" will be deleted.  Press OK to proceed.   "

gui +OwnDialogs
MsgBox
    ,0x31   ;-- 0x30 ("!" icon) + 0x1 (OK/Cancel buttons)
    ,%$ScriptName% - Confirm Delete
    ,%$Message%

IfMsgBox Cancel
    return

;-- Delete selected
ThisReminder :=0
Loop % LV_GetCount("Selected")
    {
    ThisReminder:=LV_GetNext(ThisReminder)
    if ReminderTS%ThisReminder%
        {
        ;-- Alarm window showing?
        IfWinExist % "ahk_id " . hAlarmGUI%ThisReminder%
            gui %ThisReminder%:Hide
    
        ;-- Reset all Reminder fields
        ReminderTS%ThisReminder%   :=0
        ReminderCD%ThisReminder%   :=""
        ReminderNote%ThisReminder% :=""
        ReminderSound%ThisReminder%:=""
        ReminderMode%ThisReminder% :=""
        }
    }

;-- Update RLGUI
SetTimer RLGUI_QuickUpdate,-1

;-- Housekeeping
gosub SetAlarmNag
gosub UpdateTrayTooltip
gosub SaveConfiguration
SoundPlay %$SoundsDir%\ReminderDelete.wav,Wait
return


;*****************
;*               *
;*      Edit     *
;*    (RLGUI)    *
;*               *
;*****************
RLGUI_Edit:

;-- Set GUI Default
gui %$RLGUI%:Default

;-- Bounce if more than one row is selected.
if (LV_GetCount("Selected")>1)
    return

ThisReminder :=LV_GetNext(0)

;-- Bounce if row does not contain a reminder
if not ReminderTS%ThisReminder%
    {
    SoundPlay *16  ;-- System error sound
    return
    }

;-- Bounce if Alarm Window is show
IfWinExist % "ahk_id " . hAlarmGUI%ThisReminder%
    {
    SoundPlay *16  ;-- System error sound
    return
    }

;-- Hold it
$BR_Edit:=LV_GetNext(0)
ReminderMode%$BR_Edit%:="Hold"

;--- Update RLGUI
SetTimer RLGUI_QuickUpdate,-1

;-- Housekeeping
gosub UpdateTrayTooltip
gosub SaveConfiguration
SoundPlay %$SoundsDir%\ReminderHold.wav,Wait

;-- Begin Edit
gosub BRGUI
return


;*****************
;*               *
;*      Hold     *
;*    (RLGUI)    *
;*               *
;*****************
RLGUI_Hold:

;-- Set GUI Default
gui %$RLGUI%:Default

;-- Hold selected
HoldCount    :=0
ThisReminder :=0
Loop % LV_GetCount("Selected")
    {
    ThisReminder:=LV_GetNext(ThisReminder)
    if (ReminderTS%ThisReminder% and ReminderMode%ThisReminder%<>"Hold")
        ;-- ...and Alarm window not showing
        IfWinNotExist % "ahk_id " . hAlarmGUI%ThisReminder%
            {
            ;-- Count it
            HoldCOunt++

            ;-- Set Reminder fields
            ReminderMode%ThisReminder%:="Hold"
            }
    }

;-- Bounce if nothing set to hold
if not HoldCount
    {
    SoundPlay *16  ;-- System error sound
    return
    }

;-- Update RLGUI
SetTimer RLGUI_QuickUpdate,-1

;-- Housekeeping
gosub UpdateTrayTooltip
gosub SaveConfiguration
SoundPlay %$SoundsDir%\ReminderHold.wav,Wait
return


;*****************
;*               *
;*     Start     *
;*    (RLGUI)    *
;*               *
;*****************
RLGUI_Start:

;-- Set GUI Default
gui %$RLGUI%:Default

;-- Start selected
StartCount   :=0
ThisReminder :=0
Loop % LV_GetCount("Selected")
    {
    ThisReminder:=LV_GetNext(ThisReminder)
    if (ReminderMode%ThisReminder%="Hold")
        {
        ;-- Count it
        StartCount++

        ;-- Countdown
        if ReminderCD%ThisReminder% is not Space
            {
            StringSplit $Countdown,ReminderCD%ThisReminder%,`,
        
            ;-- Convert to seconds
            $CDSeconds:=0
            if $Countdown3 is Number
                $CDSeconds:=$Countdown3
        
            if $Countdown2 is Number
                $CDSeconds:=$CDSeconds+($Countdown2*60)
        
            if $Countdown1 is Number
                $CDSeconds:=$CDSeconds+($Countdown1*3600)
        
            ;-- Set ReminderTS
            ReminderTS%ThisReminder%:=A_Now
            EnvAdd ReminderTS%ThisReminder%,$CDSeconds,Seconds
            }
        
        ;-- Clear Reminder fields
        ReminderCD%ThisReminder%  :=""
        ReminderMode%ThisReminder%:=""
        }
    }

;-- Bounce if there nothing started
if not StartCount
    {
    SoundPlay *16  ;-- System error sound
    return
    }

;-- Update RLGUI
SetTimer RLGUI_QuickUpdate,-1

;-- Housekeeping
gosub UpdateTrayTooltip
gosub SaveConfiguration
SoundPlay %$SoundsDir%\ReminderStart.wav,Wait
return


;********************
;*                  *
;*    Select All    *
;*      (RLGUI)     *
;*                  *
;********************
RLGUI_SelectAll:

;-- Set GUI Default
gui %$RLGUI%:Default

;-- Select all
LV_Modify(0,"Select")
return


;**********************
;*                    *
;*    Shut it down    *
;*       (RLGUI)      *
;*                    *
;**********************
RLGUI_Escape:
RLGUI_Close:
SetTimer RLGUI_Update,Off
gui Hide
return

;*****************
;*               *
;*    HotKeys    *
;*    (RLGUI)    *
;*               *
;*****************
;-- Begin #IfWinActive directive
#IfWinActive ahk_group $RLGUI_Group

Insert::gosub RLGUI_Add
Delete::gosub RLGUI_Delete
^a::    gosub RLGUI_SelectAll
a::     gosub RLGUI_Add
e::     gosub RLGUI_Edit
h::     gosub RLGUI_Hold
s::     gosub RLGUI_Start
F5::    gosub RLGUI_Refresh

;-- End #IfWinActive directive
#IfWinActive

;*************************
;*                       *
;*                       *
;*        Hotkeys        *
;*        (BRGUI)        *
;*                       *
;*                       *
;*************************
;-- Begin #IfWinActive directive
#IfWinActive ahk_group $BRGUI_Group

;[=======]
;[  Tab  ]
;[=======]
~Tab::

;-- Set default GUI
gui %$BRGUI%:Default

;-- Ignore if focus is not on Note field
GUIControlGet $Control,FocusV
if ($Control="$BRGUI_Note")
    {
    ;-- Skip past buttons (Move focus to Hours)
    Sleep 1       ;-- Allow original Tab key to fire
    Send {Tab 2}
        ;-- Note:  Although this method is a bit jumpy, it forces all of the
        ;   screen objects to ????? the correct characteristics (focus, xxxxxx, etc.)
    }

return

;[=============]
;[  Shift+Tab  ]
;[=============]
~+Tab::

;-- Set default GUI
gui %$BRGUI%:Default

;-- Ignore if focus is not on Hours field
GUIControlGet $Control,FocusV
if ($Control="$BRGUI_Hours")
    {
    ;-- Skip past buttons (Move focus to Hours)
    Sleep 1       ;-- Allow original Shift-Tab key to fire
    Send +{Tab 2}
        ;-- Note:  Although this method is a bit jumpy, all of the screen
        ;   to ????? the correct characteristics (focus, xxxxxx, etc.)
    }

return

;[======]
;[  F2  ]
;[======]
F2::

;-- Set default GUI
gui %$BRGUI%:Default

;-- Bounce if focus is not on Note field
GUIControlGet $Control,FocusV
if ($Control<>"$BRGUI_Note")
    return

;-- Choose note
gosub ChooseNoteGUI
return

;[==========]
;[  Ctrl+s  ]
;[==========]
^s::

;-- Set default GUI
gui %$BRGUI%:Default

;-- Ignore if focus is not on Note field
GUIControlGet $Control,FocusV
if ($Control<>"$BRGUI_Note")
    return

;-- Collect form variables
gui Submit,NoHide


;-- Error (sound only) if blank
if $BRGUI_Note is Space
    {
    SoundPlay *16  ;-- System error sound
    return
    }

;-- Error (sound only) if duplicate.  Note: Not case sensitive.
Loop Parse,$NoteList,%$GUIDelimiter%
    {
    if (A_LoopField=$BRGUI_Note)
        {
        SoundPlay *16  ;-- System error sound
        return
        }
    }

;-- Add current Note to end of the $NoteList
$NoteList.=(StrLen($NoteList) ? $GUIDelimiter:"") . $BRGUI_Note

;-- Save changes
gosub SaveConfiguration

;-- Make a noise
SoundPlay *64  ;-- Asterisk (info)
return

;[==========]
;[  Ctrl+T  ]
;[==========]
^t::
GUIControl %$BRGUI%:Focus,$BRGUI_Time
return

;-- End #IfWinActive directive
#IfWinActive


;-------------------------------------------------------------------------------
;-------------------------------------------------------------------------------
;-------------------------------------------------------------------------------
;-------------------------------------------------------------------------------
;-------------------------------------------------------------------------------
;-------------------------- Begin ChooseNoteGUI stuff --------------------------
;-------------------------------------------------------------------------------
;*******************************
;*                             *
;*                             *
;*        ChooseNoteGUI        *
;*                             *
;*                             *
;*******************************
ChooseNoteGUI:
SetTimer %A_ThisLabel%,Off

;-- Bounce (with prejudice) if there are no notes
if $NoteList is Space
    {
    SoundPlay *16  ;-- System error sound
    return
    }

;[==============]
;[  Initialize  ]
;[==============]
;-- Set to full speed while building and populating the GUI
BLStack("PushAndSet",-1)

;-- Build master list
$ChooseNoteMasterList :=""
$ChooseNoteMasterCount:=0
Loop Parse,$NoteList,%$GUIDelimiter%
    {
    $ChooseNoteMasterCount++
    $ChooseNoteMasterList.=(StrLen($ChooseNoteMasterList) ? $GUIDelimiter:"") . A_LoopField
    }

;-- Sort it.  Note: The master list is sorted in alphabetical order so that the
;   matching ListView list is also sorted.  Sorting makes it easier for the user
;   to find similar items.  Sorting here (once) instead of using the +Sort
;   option on the ListView control (sorts for every matching character)
;   significantly improves response which is especially noticeable on large and
;   very large lists.
;
Sort $ChooseNoteMasterList,D%$GUIDelimiter%

;[=============]
;[  Build GUI  ]
;[=============]
if $Font is Space
    {
    hFont:=0
    $QRFont       :=""
    $QRFontOptions:=""
    }
 else if ($Font="Message")
    {
    hFont:=Fnt_CreateMessageFont()
    $QRFont        :=Fnt_GetMessageFontName()
    $QRFontOptions :="s" . Fnt_GetMessageFontSize()
    }
 else
    {
    hFont:=Fnt_CreateFont($Font,$FontOptions)
    $QRFont       :=$Font
    $QRFontOptions:=Fnt_GetFontOptions(hFont)
    }

;-- Set GUI default
gui %$ChooseNoteGUI%:Default

;-- Disable parent and give ownership to parent GUI
gui %$BRGUI%:+Disabled
gui +Owner%$BRGUI%
    ;-- Programming note: Ownership assignment must be be performed before any
    ;   other GUI commands.

;-- Identify window handle
gui %$ChooseNoteGUI%:+LastFound
WinGet hChooseNoteGUI,ID
GroupAdd $ChooseNoteGUI_Group,ahk_id %hChooseNoteGUI%

;-- Calculate the width of the Edit and ListView controls
Fnt_DialogTemplateUnits2Pixels(hFont,200,0,EditW)
    ;-- Space for 50 average characters

;-- GUI options
gui -DPIScale +LabelChooseNoteGUI_ +Resize -MinimizeBox -MaximizeBox
gui Margin,0,0

;-- Set font
gui Font,%$QRFontOptions%,%$QRFont%

;-- Primary objects
gui Add
   ,Edit
   ,% ""
        . "w" . EditW . A_Space
        . "hWnd$ChooseNoteGUI_hSearchName "
        . "v$ChooseNoteGUI_SearchName "
        . "gChooseNoteGUI_SearchNameAction "

Edit_SetCueBanner($ChooseNoteGUI_hSearchName,"Search",True)

gui Add
   ,ListView
   ,% ""
        . "xm" . $LVPosX . A_Space
        . "w" . EditW . A_Space
        . "r11 "
        . "Count1000 "         ;-- Small medium list
        . "-Hdr "
        . "hWnd$ChooseNoteGUI_hSearchList "
        . "v$ChooseNoteGUI_SearchList "
        . "gChooseNoteGUI_SearchListAction "
   ,Note

;-- Attach
Attach($ChooseNoteGUI_hSearchName,"w")
Attach($ChooseNoteGUI_hSearchList,"w h")

;[====================]
;[  Load search list  ]
;[====================]
GUIControl -Redraw,$ChooseNoteGUI_SearchList
Loop Parse,$ChooseNoteMasterList,%$GUIDelimiter%
    LV_Add("",A_LoopField)

;-- Update columns
LV_ModifyCol(1,"Auto")
GUIControl +Redraw,$ChooseNoteGUI_SearchList

;-- Select the 1st item
LV_Modify(1,"+Select +Focus")

;-- Set focus
GUIControl Focus,$ChooseNoteGUI_SearchName

;[============]
;[  Show it!  ]
;[============]
;-- Render but don't show
gui Show,Hide,Choose Note  -  %$ChooseNoteMasterCount% / %$ChooseNoteMasterCount%

;-- Move (center) and show
MoveChildWindow($BRGUI,$ChooseNoteGUI,"Show")

;-- Reset speed
BLStack("Pop")
return


;***************************
;*                         *
;*    SearchName action    *
;*     (ChooseNoteGUI)     *
;*                         *
;***************************
ChooseNoteGUI_SearchNameAction:
Critical
    ;-- Note: For large lists (~1000+), this improves performance and reduces
    ;   flickering a bit.  May not be desirable for very large lists (5000+).

;-- Collect form values
gui Submit,NoHide

;-- Do nothing if the user has entered a word delimiter, i.e. space
if (SubStr($ChooseNoteGUI_SearchName,0)=A_Space)
    return

;-- Rebuild search list
GUIControl -Redraw,$ChooseNoteGUI_SearchList
LV_Delete()
$ChooseNoteFoundCount:=0
Loop Parse,$ChooseNoteMasterList,%$GUIDelimiter%
    {
    $ChooseNoteMatch      :=False
    $ChooseNoteMasterRcd  :=A_LoopField

    ;-- Show all records if SearchName is null
    if ($ChooseNoteGUI_SearchName="")
        $ChooseNoteMatch:=True
     else
        {
        ;-- Exact match?
        if InStr($ChooseNoteMasterRcd,$ChooseNoteGUI_SearchName)
            $ChooseNoteMatch:=True
         else
            {
            $ChooseNoteMatch:=True

            ;-- Look for an "all words" match
            Loop Parse,$ChooseNoteGUI_SearchName,%A_Space%
                {
                ;-- Skip extra spaces
                if A_LoopField is Space
                    Continue

                ;-- Stop on first non-match
                if not InStr($ChooseNoteMasterRcd,A_LoopField)
                    {
                    $ChooseNoteMatch:=False
                    Break
                    }
                }
            }
        }

    if $ChooseNoteMatch
        {
        $ChooseNoteFoundCount++
        LV_Add("",$ChooseNoteMasterRcd)
        }
    }

if LV_GetCount()
    LV_Modify(1,"+Select +Focus")

GUIControl +Redraw,$ChooseNoteGUI_SearchList
WinSetTitle Choose Note  -  %$ChooseNoteFoundCount% / %$ChooseNoteMasterCount%
return


;***************************
;*                         *
;*    SearchList action    *
;*     (ChooseNoteGUI)     *
;*                         *
;***************************
ChooseNoteGUI_SearchListAction:
if (A_GUIControlEvent="DoubleClick")
    if LV_GetNext(0)
        gosub ChooseNoteGUI_Select

return


;*************************
;*                       *
;*         Select        *
;*    (ChooseNoteGUI)    *
;*                       *
;*************************
ChooseNoteGUI_Select:

;-- Set GUI default
gui %$ChooseNoteGUI%:Default  ;-- Required to support independent threads

;-- Bounce if nothing is selected
if not ($ChooseNoteGUI_Row:=LV_GetNext(0))
    return

;-- Collect selected note
LV_GetText($ChooseNoteGUI_Note,$ChooseNoteGUI_Row,1)

;-- Shut down GUI
gosub ChooseNoteGUI_Close

;-- Reset GUI default
gui %$BRGUI%:Default

;-- Update the note
GUIControl,,$BRGUI_Note,%$ChooseNoteGUI_Note%
GUIControl Focus,$BRGUI_Note
return


;*************************
;*                       *
;*     Close up shop     *
;*    (ChooseNoteGUI)    *
;*                       *
;*************************
ChooseNoteGUI_Escape:
ChooseNoteGUI_Close:

;-- Enable parent window
gui %$BRGUI%:-Disabled

;-- Destroy the current GUI so that it can be reused
gui %$ChooseNoteGUI%:Destroy
    ;-- Note: The GUI is specified because this routine may be initiated by an
    ;   independent thread.

return


;*************************
;*                       *
;*        Hotkeys        *
;*    (ChooseNoteGUI)    *
;*                       *
;*************************
;-- Begin #IfWinActive directive
#IfWinActive ahk_group $ChooseNoteGUI_Group

Enter::      
NumpadEnter::
gosub ChooseNoteGUI_Select
return

~Up::
~Down::
GUIControlGet $Control,%$ChooseNoteGUI%:FocusV
if ($Control="$ChooseNoteGUI_SearchName")
    {
    Sleep 1  ;-- Allow key to occur within the edit field
    GUIControl %$ChooseNoteGUI%:Focus,$ChooseNoteGUI_SearchList
    }

return

;-- End #IfWinActive directive
#IfWinActive

;-------------------------------------------------------------------------------
;-------------------------------------------------------------------------------
;-------------------------------------------------------------------------------
;-------------------------------------------------------------------------------
;-------------------------------------------------------------------------------
;--------------------------- End ChooseNoteGUI stuff ---------------------------
;-------------------------------------------------------------------------------


;-------------------------------------------------------------------------------
;-------------------------------------------------------------------------------
;-------------------------------------------------------------------------------
;-------------------------------------------------------------------------------
;-------------------------------------------------------------------------------
;---------------------------- Begin OptionsGUI Stuff ---------------------------
;-------------------------------------------------------------------------------
;*****************************
;*                           *
;*                           *
;*        Options GUI        *
;*                           *
;*                           *
;*****************************
OptionsGUI:

;-- Already open
if hOptionsGUI
    ifWinExist ahk_id %hOptionsGUI%
        {
        WinActivate
        return
        }

;[==============]
;[  Initialize  ]
;[==============]
$OptionsGUI_BR_Hotkey       :=$BR_Hotkey
$OptionsGUI_RL_Hotkey       :=$RL_Hotkey

$OptionsGUI_Font            :=$Font
$OptionsGUI_FontOptions     :=$FontOptions

$OptionsGUI_SavedFont       :=$Font
$OptionsGUI_SavedFontOptions:=$FontOptions

$OptionsGUI_StartProgramOnStartup:=False
if A_IsCompiled
    IfExist %A_StartUp%\%$ScriptName%.lnk
        $OptionsGUI_StartProgramOnStartup:=True

;-- If necessary, create SpVoice instance
if not $OptionsGUI_SpVoice
    $OptionsGUI_SpVoice:=ComObjCreate("SAPI.SpVoice")

;-- If necessary, set $TTSVoice to default voice
if $TTSVoice is Space
    $TTSVoice:=$OptionsGUI_SpVoice.Voice.GetAttribute("Name")

;-- Build a list of voices
$TTSVoiceList:=""
Loop % $OptionsGUI_SpVoice.GetVoices.Count
    $TTSVoiceList.=(StrLen($TTSVoiceList) ? "|":"")
        . $OptionsGUI_SpVoice.GetVoices.Item(A_Index-1).GetAttribute("Name")

;[========]
;[  Menu  ]
;[========]
;-- Initialize
Menu OptionsGUI_NLE_ContextMenu,Add     ;-- Stub.  Needed for first call.
Menu OptionsGUI_NLE_ContextMenu,Delete  ;-- Reset menu

;-- Build menu
Menu OptionsGUI_NLE_ContextMenu,Add,%s_Add_MI%,         OptionsGUI_NLE_Add

Menu OptionsGUI_NLE_ContextMenu,Add,%s_Edit_MI%,        OptionsGUI_NLE_Edit
Menu OptionsGUI_NLE_ContextMenu,Default,%s_Edit_MI%

Menu OptionsGUI_NLE_ContextMenu,Add,%s_Delete_MI%,      OptionsGUI_NLE_Delete
Menu OptionsGUI_NLE_ContextMenu,Add
Menu OptionsGUI_NLE_ContextMenu,Add,%s_MoveToTop_MI%,   OptionsGUI_NLE_MoveTop
Menu OptionsGUI_NLE_ContextMenu,Add,%s_MoveUp_MI%,      OptionsGUI_NLE_MoveUp
Menu OptionsGUI_NLE_ContextMenu,Add,%s_MoveDown_MI%,    OptionsGUI_NLE_MoveDown
Menu OptionsGUI_NLE_ContextMenu,Add,%s_MoveToBottom_MI%,OptionsGUI_NLE_MoveBottom
Menu OptionsGUI_NLE_ContextMenu,Add
Menu OptionsGUI_NLE_ContextMenu,Add,%s_Sort_MI%,        OptionsGUI_NLE_Sort
Menu OptionsGUI_NLE_ContextMenu,Add,%s_SortDesc_MI%,    OptionsGUI_NLE_SortDesc

;[=============]
;[  Build GUI  ]
;[=============]
if $Font is Space
    {
    hFont:=0
    $QRFont       :=""
    $QRFontOptions:=""
    }
 else if ($Font="Message")
    {
    hFont:=Fnt_CreateMessageFont()
    $QRFont       :=Fnt_GetMessageFontName()
    $QRFontOptions:="s" . Fnt_GetMessageFontSize()
    }
 else
    {
    hFont:=Fnt_CreateFont($Font,$FontOptions)
    $QRFont       :=$Font
    $QRFontOptions:=Fnt_GetFontOptions(hFont)
    }

;-- Set GUI default
gui %$OptionsGUI%:Default

;-- Identify Window ID
gui +LastFound
WinGet hOptionsGUI,ID
GroupAdd $OptionsGUI_Group,ahk_id %hOptionsGUI%

;-- GUI options
;;;;;gui +Owner          ;-- No taskbar icon                  ??????????????????????
gui +AlwaysOnTop  ;-- Must-have option
gui -DPIScale +LabelOptionsGUI_ +Resize -MinimizeBox -MaximizeBox +MinSize
Fnt_GetDefaultGUIMargins(hFont,MarginX,MarginY)
MarginX :=MarginY
gui Margin,%MarginX%,%MarginY%

;-- Set font
gui Font,%$QRFontOptions%,%$QRFont%

;-- Calculate width and height of the tab control
Fnt_DialogTemplateUnits2Pixels(hFont,208,160,TabW,TabH)
    ;-- Approximately 52 characters wide by 20 characters high

;[=======]
;[  Tab  ]
;[=======]
gui Add
   ,Tab2
   ,% ""
        . "xm "
        . "y" . MarginY . A_Space
        . "w" . TabW . A_Space
        . "h" . TabH . A_Space
        . "hWnd$OptionsGUI_hTab "
        . "v$OptionsGUI_Tab "
        . "gOptionsGUI_Tab "
   ,General|Windows|Notes|Snooze|Sounds|TTS

;----------------
;-- Tab: General
;----------------
gui Tab,General

GroupBoxW  :=TabW-(MarginX*2)
GroupBoxH  :=Round((TabH-(MarginY*5))/2)
GroupBoxH  :=TabH-(MarginY*5)
GroupBox1H :=Round(GroupBoxH*0.22)
GroupBox2H :=Round(GroupBoxH*0.33)
GroupBox3H :=GroupBoxH-GroupBox1H-GroupBox2H

gui Add
   ,GroupBox
   ,% ""
        . "xm+" . MarginX . A_Space
        . "y" . MarginY*5 . A_Space
        . "w" . GroupBoxW . A_Space
        . "h" . GroupBox1H . A_Space
        . "hWnd$OptionsGUI_hStartupGB "
   ,Startup

;;;;;-- ##### Commented out for now.  May need to add back if more controls
;;;;;   are added to group.
;;;;;
;;;;;gui Add
;;;;;   ,Edit
;;;;;   ,% ""
;;;;;        . "xp+" . MarginX . A_Space
;;;;;        . "yp+" . MarginY*3 . A_Space
;;;;;        . "Hidden "
;;;;;   ,Dummy
;;;;;        ;-- This dummy control is used to establish the height for the following
;;;;;        ;   control

gui Add
   ,CheckBox
   ,% ""
        . "xp+" . MarginX . A_Space
        . "yp+" . MarginY*3 . A_Space
        . "Checked" . $OptionsGUI_StartProgramOnStartup . A_Space
        . "Section "
        . "v$OptionsGUI_StartProgramOnStartup "
   ,Start program when Windows starts

;-- Disable if running script
if not A_IsCompiled
    GUIControl Disable,$OptionsGUI_StartProgramOnStartup

gui Add
   ,GroupBox
   ,% ""
        . "xm+" . MarginX . A_Space
        . "y" . (MarginY*5)+GroupBox1H . A_Space
        . "w" . TabW-(MarginX*2) . A_Space
        . "h" . GroupBox2H . A_Space
        . "hWnd$OptionsGUI_hFontGB "
   ,Font

gui Add
   ,Edit
   ,% ""
        . "xp+" . MarginX . A_Space
        . "yp+" . MarginY*3 . A_Space
        . "Hidden "
   ,Dummy
        ;-- This dummy control is used to establish the height for the following
        ;   controls

gui Add
   ,Radio
   ,% ""
        . "xp yp hp "
        . "v$OptionsGUI_DefaultFont "
        . "gOptionsGUI_FontAction "
   ,Default

gui Add
   ,Radio
   ,% ""
        . "x+" . MarginX . " hp "
        . "v$OptionsGUI_MessageFont "
        . "gOptionsGUI_FontAction "
   ,Message

gui Add
   ,Radio
   ,% ""
        . "x+" . MarginX . " hp "
        . "v$OptionsGUI_CustomFont "
        . "gOptionsGUI_FontAction "
   ,Custom

gui Add
   ,Button
   ,% ""
        . "x+0 hp "
        . "v$OptionsGUI_ChooseCustomFont "
        . " gOptionsGUI_ChooseCustomFont "
   ,...

HelpButtonW :=Fnt_GetStringWidth(hFont,"Helpxxxxx")
if Fnt_IsFixedPitchFont(hFont)
    HelpButtonW-=Fnt_GetFontAvgCharWidth(hFont)

gui Add
   ,Button
   ,% ""
        . "xs "
        . "y+1 "
        . "w" . HelpButtonW . A_Space
        . "  gOptionsGUI_FontHelp "
   ,&Help

;-- Check the appropriate font option
if ($Font="")
    GUIControl,,$OptionsGUI_DefaultFont,1
 else if ($Font="Message")
    GUIControl,,$OptionsGUI_MessageFont,1
 else
    GUIControl,,$OptionsGUI_CustomFont,1

;-- Enable/Disable ChooseCustomFont button
gosub OptionsGUI_FontAction

gui Add
   ,GroupBox
   ,% ""
        . "xm+" . MarginX . A_Space
        . "y" . (MarginY*5)+GroupBox1H+GroupBox2H . A_Space
        . "w" . TabW-(MarginX*2) . A_Space
        . "h" . GroupBox3H . A_Space
        . "hWnd$OptionsGUI_hAlarmSoundsGB "
   ,Alarm Sounds

gui Add
   ,Edit
   ,% ""
        . "xp+" . MarginX . A_Space
        . "yp+" . MarginY*3 . A_Space
        . "Hidden "
   ,Dummy
        ;-- This dummy control is used to establish the height for the following
        ;   2 controls

gui Add
   ,CheckBox
   ,% "xp yp hp "
        . "Checked" . $PlayAlarmSound . A_Space
        . "Section "
        . "v$OptionsGUI_PlayAlarmSound "
   ,Play Alarm Sound

gui Add
   ,CheckBox
   ,% "xs y+0 hp "
        . "Checked" . $PlayAlarmNagSound . A_Space
        . "v$OptionsGUI_PlayAlarmNagSound "
        . "gOptionsGUI_PlayAlarmNagSoundAction "
   ,Play Alarm Nag sound


gui Add
   ,Edit
   ,% ""
        . "xs+" . MarginX*2.5 . A_Space
        . "y+0 "
        . "w" . Fnt_GetStringWidth(hFont,"ixx888xxx") . A_Space
        . "Right "
        . "v$OptionsGUI_NagInterval "

gui Add
   ,UpDown
   ,Range10-999
   ,%$NagInterval%

gui Add
   ,Text
   ,x+4
   ,Interval (in seconds)

;----------------
;-- Tab: Windows
;----------------
GroupBoxW :=TabW-(MarginX*2)
GroupBoxH :=Round((TabH-(MarginY*5))/2)

gui Tab,Windows
gui Add
   ,GroupBox
   ,% ""
        . "xm+" . MarginX . A_Space
        . "y" . MarginY*5 . A_Space
        . "w" . GroupBoxW . A_Space
        . "h" . GroupBoxH . A_Space
        . "hWnd$OptionsGUI_hBuildReminderGB "
   ,Add Reminder window

gui Add
   ,Edit
   ,% ""
        . "xp+" . MarginX . A_Space
        . "yp+" . MarginY*3 . A_Space
        . "Hidden "
   ,Dummy
        ;-- This dummy control is used to establish the height for the following
        ;   2 controls

gui Add
   ,CheckBox
   ,% ""
        . "xp yp hp "
        . "Checked" . $BR_DefaultTray . A_Space
        . "Section "
        . "v$OptionsGUI_BR_DefaultTray "
        . "gOptionsGUI_BR_DefaultTray "
   ,Default Tray Window

gui Add
   ,CheckBox
   ,% ""
        . "xs y+0 hp "
        . "Checked" . $BR_EnableHotkey . A_Space
        . "v$OptionsGUI_BR_EnableHotkey "
   ,Global Hotkey

Fnt_DialogTemplateUnits2Pixels(hFont,168,0,HKDescW)
    ;-- Enough space for 42 average characters

gui Add
   ,Edit
   ,% ""
        . "xs+" . Round(MarginX*2.5) . A_Space
        . "y+0 "
        . "w" . HKDescW . A_Space
        . "r1 "
        . "+ReadOnly "
        . "v$OptionsGUI_BR_HotkeyDesc "
   ,% HotkeyDescription($BR_Hotkey)

gui Add
   ,Button
   ,% ""
        . "x+0 hp "
        . "gOptionsGUI_BR_Hotkey "
  ,...

gui Add
   ,GroupBox
   ,% ""
        . "xm+" . MarginX . A_Space
        . "y" . (MarginY*5)+GroupBoxH . A_Space
        . "w" . TabW-(MarginX*2) . A_Space
        . "h" . GroupBoxH . A_Space
        . "hWnd$OptionsGUI_hReminderListGB "
   ,Reminder List window

gui Add
   ,Edit
   ,% ""
        . "xp+" . MarginX . A_Space
        . "yp+" . MarginY*3 . A_Space
        . "Hidden "
   ,Dummy
        ;-- This dummy control is used to establish the height for the following
        ;   2 controls

gui Add
   ,CheckBox
   ,% ""
        . "xp yp hp "
        . "Checked" . $RL_DefaultTray . A_Space
        . "Section "
        . "v$OptionsGUI_RL_DefaultTray "
        . "gOptionsGUI_RL_DefaultTray "
   ,Default Tray Window

gui Add
   ,CheckBox
   ,% ""
        . "xs y+0 hp "
        . "Checked" . $RL_EnableHotkey . A_Space
        . "v$OptionsGUI_RL_EnableHotkey "
   ,Global Hotkey

gui Add
   ,Edit
   ,% ""
        . "xs+" . Round(MarginX*2.5) . A_Space
        . "y+0 "
        . "w" . HKDescW . A_Space
        . "r1 "
        . "+ReadOnly "
        . "v$OptionsGUI_RL_HotkeyDesc "
   ,% HotkeyDescription($RL_Hotkey)

gui Add
   ,Button
   ,% ""
        . "x+0 hp "
        . "gOptionsGUI_RL_Hotkey "
   ,...

gui Add
   ,CheckBox
   ,% ""
        . "xs y+0 hp "
        . "Checked" . $RL_SavePos . A_Space
        . "v$OptionsGUI_RL_SavePos "
   ,Save window position and size

;--------------
;-- Tab: Notes
;--------------
GroupBoxW :=TabW-(MarginX*2)
GroupBoxH :=TabH-(MarginY*5)

gui Tab,Notes
gui Add
   ,GroupBox
   ,% ""
        . "xm+" . MarginX . A_Space
        . "y" . MarginY*5 . A_Space
        . "w" . GroupBoxW . A_Space
        . "h" . GroupBoxH . A_Space
        . "hWnd$OptionsGUI_hNoteListEditorGB "
   ,Note List Editor

MaxW        :=GroupBoxW-(MarginX*2)
NoteListW   :=Round(MaxW*0.42)
NoteDetailW :=MaxW-NoteListW

gui Add
   ,Text
   ,% ""
        . "xp+" . MarginX . A_Space
        . "yp+" . MarginY*3 . A_Space
        . "w" . NoteListW . A_Space
        . "Section "
   ,Note List

gui Add
   ,Text
   ,% ""
        . "x+0 "
        . "hWnd$OptionsGUI_NLE_Detail_hHeader "
   ,Detail

gui Add
   ,ListView
   ,% ""
        . "xs y+0 "
        . "w" . NoteListW . A_Space
        . "r9 "
        . "+AltSubmit "
        . "+BackgroundE8E8FF "      ;-- Original F8F8FF
        . "Count200 "               ;-- Medium small list.  Increase if necessary
        . "-Hdr "
        . "+LV0x8000 "              ;-- LVS_EX_BORDERSELECT
        . "-Multi "
        . "Section "
        . "hWnd$OptionsGUI_hNoteList "
        . "v$OptionsGUI_NoteList "
        . "gOptionsGUI_NLE_NoteList "
   ,Note

;-- Populate ListView
Loop Parse,$NoteList,%$GUIDelimiter%
    LV_Add("",A_LoopField)

gui Add
   ,Edit
   ,% ""
        . "x+0 ys "
        . "w" . NoteDetailW . A_Space
        . "hp "
        . "+ReadOnly "
        . "hWnd$OptionsGUI_NLE_hDetail "
        . "v$OptionsGUI_NLE_Detail "

NLEButtonW :=Fnt_GetStringWidth(hFont,"Addii")
gui Add
   ,Button
   ,% ""
        . "xs "
        . "w" . NLEButtonW . A_Space
        . "hWnd$OptionsGUI_NLE_hAddButton "
        . "gOptionsGUI_NLE_Add "
   ,Add

gui Add
   ,Button
   ,% ""
        . "x+0 wp hp "
        . "hWnd$OptionsGUI_NLE_hDeleteButton "
        . "gOptionsGUI_NLE_Delete "
   ,Del

gui Add
   ,Button
   ,% ""
        . "x+0 xs+" . NoteListW-(NLEButtonW*2) . A_Space
        . "wp hp "
        . "hWnd$OptionsGUI_NLE_hMoveUpButton "
        . "gOptionsGUI_NLE_MoveUp "
   ,Up

gui Add,Button
   ,% ""
        . "x+0 wp hp "
        . "hWnd$OptionsGUI_NLE_hMoveDownButton "
        . "gOptionsGUI_NLE_MoveDown "
   ,Dn


HelpButtonW :=Fnt_GetStringWidth(hFont,"Helpxxxxx")
if Fnt_IsFixedPitchFont(hFont)
    HelpButtonW-=Fnt_GetFontAvgCharWidth(hFont)

gui Add
   ,Button
   ,% ""
        . "x+0 "
        . "xs+" . NoteListW+NoteDetailW-HelpButtonW . A_Space
        . "w" . HelpButtonW . A_Space
        . "hp "
        . "hWnd$OptionsGUI_NLE_hHelpButton "
        . "gOptionsGUI_NLE_Help "
   ,&Help

;---------------
;-- Tab: Snooze
;---------------
GroupBoxW :=TabW-(MarginX*2)
GroupBoxH :=TabH-(MarginY*5)

gui Tab,Snooze
gui Add
   ,GroupBox
   ,% ""
        . "xm+" . MarginX . A_Space
        . "y" . MarginY*5 . A_Space
        . "w" . GroupBoxW . A_Space
        . "h" . GroupBoxH . A_Space
        . "hWnd$OptionsGUI_hSnoozeGB "
   ,Snooze Dropdown List - (One snooze period per line)

SnoozeListW :=GroupBoxW-(MarginX*2)
SnoozeListH :=GroupBoxH-(MarginY*4)

;-- Replace $GUIDelimiter characters with NL characters for display/edit
StringReplace $OptionsGUI_SnoozeDDL,$SnoozeDDL,%$GUIDelimiter%,`n,All

gui Add
   ,Edit
   ,% ""
        . "xp+" . MarginX . A_Space
        . "yp+" . MarginY*3 . A_Space
        . "w" . SnoozeListW . A_Space
        . "h" . SnoozeListH . A_Space
        . "-Wrap "
        . "hWnd$OptionsGUI_hSnoozeDDL "
        . "v$OptionsGUI_SnoozeDDL "
   ,%$OptionsGUI_SnoozeDDL%

;---------------
;-- Tab: Sounds
;---------------
GroupBoxW :=TabW-(MarginX*2)
GroupBoxH :=TabH-(MarginY*5)

gui Tab,Sounds
gui Add
   ,GroupBox
   ,% ""
        . "xm+" . MarginX . A_Space
        . "y" . MarginY*5 . A_Space
        . "w" . GroupBoxW . A_Space
        . "h" . GroupBoxH . A_Space
        . "hWnd$OptionsGUI_hSoundsGB "
   ,Sounds (Future)

;------------
;-- Tab: TTS
;------------
GroupBoxW :=TabW-(MarginX*2)
GroupBoxH :=TabH-(MarginY*5)

gui Tab,TTS
gui Add
   ,GroupBox
   ,% ""
        . "xm+" . MarginX . A_Space
        . "y" . MarginY*5 . A_Space
        . "w" . GroupBoxW . A_Space
        . "h" . GroupBoxH . A_Space
        . "hWnd$OptionsGUI_hTTSGB "
   ,Text-To-Speech

gui Add
   ,Edit
   ,% ""
        . "xp+" . MarginX . A_Space
        . "yp+" . MarginY*3 . A_Space
        . "Hidden "
   ,Dummy
        ;-- This dummy control is used to establish the height for the following
        ;   control

gui Add
   ,CheckBox
   ,% ""
        . "xp yp hp "
        . "Checked" . $SpeakOnAlarm . A_Space
        . "Section "
        . "v$OptionsGUI_SpeakOnAlarm "
   ,Speak Note Text on Alarm

PromptW :=Fnt_GetStringWidth(hFont,"Priority:xx")
Fnt_DialogTemplateUnits2Pixels(hFont,140,0,DropDownListW)
    ;-- Enough space for 35 average characters

gui Add
   ,Text
   ,% ""
        . "xs "
        . "w" . PromptW . A_Space
   ,Voice:

gui Add
   ,DropDownList
   ,% ""
        . "x+0 "
        . "w" . DropDownListW . A_Space
        . "hp r5 "
        . "v$OptionsGUI_TTSVoice "
   ,%$TTSVoiceList%

GUIControl
    ,ChooseString
    ,$OptionsGUI_TTSVoice
    ,%$TTSVoice%

gui Add
   ,Text
   ,% ""
        . "xs y+0 "
        . "w" . PromptW . A_Space
        . "hp "
   ,Priority:

gui Add
   ,DropDownList
   ,% ""
        . "x+0 "
        . "w" . DropDownListW . A_Space
        . "hp r3 "
        . "+AltSubmit "
        . "v$OptionsGUI_TTSPriority "
   ,Normal|Alert|Over

GUIControl
    ,Choose
    ,$OptionsGUI_TTSPriority
    ,% $TTSPriority+1

HelpButtonW :=Fnt_GetStringWidth(hFont,"Helpxxxxx")
if Fnt_IsFixedPitchFont(hFont)
    HelpButtonW-=Fnt_GetFontAvgCharWidth(hFont)

gui Add
   ,Button
   ,% ""
        . "xs "
        . "y+" . MarginY*3 . A_Space
        . "w" . HelpButtonW . A_Space
        . "hWnd$OptionsGUI_TTS_hHelpButton "
        . "gOptionsGUI_TTSHelp "
   ,&Help

;-- End of tabs
gui Tab

;-- Select last-used tab
iniRead $OptionsGUI_Tab,%$ConfigFile%,OptionsGUI,Tab,%A_Space%
    ;-- Recent and possibly future programming changes have corrupted the value
    ;   of the $OptionsGUI_Tab at this point.  Re-collect this value (the
    ;   last-used tab) from the configuration file.

if $OptionsGUI_Tab is not Space
    GUIControl Choose,$OptionsGUI_Tab,%$OptionsGUI_Tab%

;-----------
;-- Buttons
;-----------
ButtonW :=Fnt_GetStringWidth(hFont,"Cancelxxxxxx")
if Fnt_IsFixedPitchFont(hFont)
    ButtonW-=Fnt_GetFontAvgCharWidth(hFont)

gui Add
   ,Button
   ,% ""
        . "xm "
        . "y" . TabH+(MarginY*2) . A_Space
        . "w" . ButtonW . A_Space
        . "hWnd$OptionsGUI_hSaveButton "
        . "gOptionsGUI_SaveButton "
   ,&Save

gui Add
   ,Button
   ,% ""
        . "x+" . MarginX . A_Space
        . "wp hp "
        . "hWnd$OptionsGUI_hCancelButton "
        . "v$OptionsGUI_CancelButton "
        . "gOptionsGUI_Close "
   ,Cancel

;--------------
;-- Initialize
;--------------
gosub OptionsGUI_PlayAlarmNagSoundAction
GUIControl Focus,$OptionsGUI_CancelButton

;----------
;-- Attach
;----------
Attach($OptionsGUI_hTab,               "w h")
Attach($OptionsGUI_hStartupGB,         "w")
Attach($OptionsGUI_hFontGB,            "w")
Attach($OptionsGUI_hAlarmSoundsGB,     "w")
Attach($OptionsGUI_hBuildReminderGB,   "w")
Attach($OptionsGUI_hReminderListGB,    "w")
Attach($OptionsGUI_hNoteListEditorGB,  "w h")
Attach($OptionsGUI_NLE_Detail_hHeader, "x0.4")
Attach($OptionsGUI_hNoteList,          "w0.42 h")
Attach($OptionsGUI_NLE_hDetail,        "w0.58 h x0.42")
Attach($OptionsGUI_NLE_hAddButton,     "y r")
Attach($OptionsGUI_NLE_hDeleteButton,  "y r")
Attach($OptionsGUI_NLE_hMoveUpButton,  "x0.42 y r")
Attach($OptionsGUI_NLE_hMoveDownButton,"x0.42 y r")
Attach($OptionsGUI_NLE_hHelpButton,    "x y")
Attach($OptionsGUI_hSnoozeGB,          "w h")
Attach($OptionsGUI_hSnoozeDDL,         "w h")
Attach($OptionsGUI_hSoundsGB,          "w h")
Attach($OptionsGUI_hTTSGB,             "w h")
Attach($OptionsGUI_hSaveButton,        "y r")
Attach($OptionsGUI_hCancelButton,      "y r")

;[============]
;[  Show it!  ]
;[============]
gui Show,,%$ScriptName% Options
return


;**********************
;*                    *
;*    Context menu    *
;*       (RLGUI)      *
;*                    *
;**********************
OptionsGUI_ContextMenu:
;-- Set GUI default
gui %$OptionsGUI%:Default

;-- ListView object?
if (A_GUIControl="$OptionsGUI_NoteList")
    Menu OptionsGUI_NLE_ContextMenu,Show,%A_GuiX%,%A_GuiY%

return

;--- ###### Title TBD
OptionsGUI_ChooseCustomFont:
if not Fnt_ChooseFont(hOptionsGUI,$OptionsGUI_Font,$OptionsGUI_FontOptions,False)
    return

$OptionsGUI_SavedFont       :=$OptionsGUI_Font
$OptionsGUI_SavedFontOptions:=$OptionsGUI_FontOptions
return


;**********************
;*                    *
;*       Resize       *
;*    (OptionsGUI)    *
;*                    *
;**********************
OptionsGUI_Size:

;-- Minimize?
if (A_EventInfo=1)
    return

;-- Resize ListView column
GUIControlGet $OptionsGUI_NoteList,Pos
LV_ModifyCol(1,$OptionsGUI_NoteListW-(CXVSCROLL+4))
return


;************************
;*                      *
;*    Play Alarm Nag    *
;*     Sound Action     *
;*     (OptionsGUI)     *
;*                      *
;************************
OptionsGUI_PlayAlarmNagSoundAction:
GUIControlGet $OptionsGUI_PlayAlarmNagSound,,$OptionsGUI_PlayAlarmNagSound

if $OptionsGUI_PlayAlarmNagSound
    GUIControl Enable,$OptionsGUI_NagInterval
 else
    GUIControl,Disable,$OptionsGUI_NagInterval

return


;**********************
;*                    *
;*    Misc. Action    *
;*    (OptionsGUI)    *
;*                    *
;**********************
OptionsGUI_FontAction:
gui Submit,NoHide
if $OptionsGUI_DefaultFont
    {
    $OptionsGUI_Font:=""
    $OptionsGUI_FontOptions:=""
    GUIControl Disable,$OptionsGUI_ChooseCustomFont
    }
 else if $OptionsGUI_MessageFont
    {
    $OptionsGUI_Font:="Message"
    $OptionsGUI_FontOptions:=""
    GUIControl Disable,$OptionsGUI_ChooseCustomFont
    }
 else
    {
    $OptionsGUI_Font:=""
    $OptionsGUI_FontOptions:=""
    if $OptionsGUI_SavedFont and $OptionsGUI_SavedFontOptions
        {
        $OptionsGUI_Font       :=$OptionsGUI_SavedFont
        $OptionsGUI_FontOptions:=$OptionsGUI_SavedFontOptions
        }

    GUIControl Enable,$OptionsGUI_ChooseCustomFont
    }

return


OptionsGUI_FontHelp:
$HelpFile :=$HelpFile_Font
$HelpTitle:="Font Help"
gosub HelpGUI
return


OptionsGUI_BR_DefaultTray:
GUIControlGet $OptionsGUI_BR_DefaultTray,,$OptionsGUI_BR_DefaultTray
if $OptionsGUI_BR_DefaultTray
    GUIControl,,$OptionsGUI_RL_DefaultTray,%False%

return


OptionsGUI_RL_DefaultTray:
GUIControlGet $OptionsGUI_RL_DefaultTray,,$OptionsGUI_RL_DefaultTray
if $OptionsGUI_RL_DefaultTray
    GUIControl,,$OptionsGUI_BR_DefaultTray,%False%

return


OptionsGUI_BR_Hotkey:
$Hotkey:=HotkeyGUI($OptionsGUI,$OptionsGUI_BR_Hotkey)
if not ErrorLevel
    {
    $OptionsGUI_BR_Hotkey:=$Hotkey
    GUIControl,,$OptionsGUI_BR_HotkeyDesc,% HotkeyDescription($OptionsGUI_BR_Hotkey)
    }

return


OptionsGUI_RL_Hotkey:
$Hotkey:=HotkeyGUI($OptionsGUI,$OptionsGUI_RL_Hotkey)
if not ErrorLevel
    {
    $OptionsGUI_RL_Hotkey:=$Hotkey
    GUIControl,,$OptionsGUI_RL_HotkeyDesc,% HotkeyDescription($OptionsGUI_RL_Hotkey)
    }

return


OptionsGUI_NLE_NoteList:
Critical

if (A_GUIEvent="DoubleClick")
    {
    ;-- Call routine via a timer, i.e. independent thread, allowing this
    ;   critical thread to end normally.
    SetTimer OptionsGUI_NLE_Edit,1
    return
    }
 else if (A_GUIEvent=="I")  ;-- Item change
    {
    if ErrorLevel contains S
        {
        Loop Parse,ErrorLevel,,%A_Space%
            {
            ;-- Select
            if (A_LoopField=="S")
                {
                ;-- Populate Note (Detail)
                LV_GetText($OptionsGUI_NLE_Detail,A_EventInfo,1)
                GUIControl,,$OptionsGUI_NLE_Detail,%$OptionsGUI_NLE_Detail%
                return
                }

            ;-- Deselect
            if (A_LoopField=="s")
                {
                ;-- Clear Note (Detail)
                $OptionsGUI_NLE_Detail:=""
                GUIControl,,$OptionsGUI_NLE_Detail,%$OptionsGUI_NLE_Detail%
                return
                }
            }
        }
    }

return


;*****************************************
;*                                       *
;*                 Insert                *
;*    (OptionsGUI - Note List Editor)    *
;*                                       *
;*****************************************
OptionsGUI_NLE_Add:

;-- Set GUI default
gui %$OptionsGUI%:Default  ;-- Required to support independent threads

;-- Insert
if LV_GetCount("Selected")
    {
    ;-- Insert in place
    l_Row:=LV_GetNext(0)
    LV_Insert(l_Row,"","-- New --")
    LV_Modify(0,"-Select")                  ;-- Unselect all
    LV_Modify(l_Row,"+Select +Focus +Vis")  ;-- Select new
    }
 else
    {
    ;-- Add to the end
    LV_Add("+Select +Focus","-- New --")
    LV_Modify(LV_GetNext(0),"+Vis")
    }

;-- Housekeeping
Sleep 50  ;-- Allow NoteList actions to complete

;-- Edit new item
RC :=LVM_ItemManagerGUI($OptionsGUI
    ,$OptionsGUI_hNoteList
    ,LVM_GetNext($OptionsGUI_hNoteList,-1,"Selected")   ;-- Item
    ,0                                                  ;-- Column
    ,"Edit"                                             ;-- Mode
    ,"wc65 r7 +WantReturn"                              ;-- Edit options
    ,""                                                 ;-- Handler
    ,"Add Note")                                        ;-- Title
;;;;;    ,p_GBTitle=""                                  ;-- Groupbox Title
;;;;;    ,p_Position="Center")

if (RC=-2)  ;-- User cancelled
    {
    ;-- Delete
    gosub OptionsGUI_NLE_Delete
    return
    }

;-- Populate Note (Detail)
LV_GetText($OptionsGUI_NLE_Detail,RC+1,1)
GUIControl,,$OptionsGUI_NLE_Detail,%$OptionsGUI_NLE_Detail%
return



;*****************************************
;*                                       *
;*                 Delete                *
;*    (OptionsGUI - Note List Editor)    *
;*                                       *
;*****************************************
OptionsGUI_NLE_Delete:
GUIControl Focus,$OptionsGUI_NoteList

;-- Set GUI default
gui %$OptionsGUI%:Default  ;-- Required to support independent threads

;[===================]
;[  Delete selected  ]
;[===================]
;-- Clear note
$OptionsGUI_NLE_Detail:=""
GUIControl,,$OptionsGUI_NLE_Detail,%$OptionsGUI_NLE_Detail%

;-- Redraw off
GUIControl -Redraw,$OptionsGUI_NoteList

;-- Delete row(s) from list
Loop
    {
    l_Row:=LV_GetNext(0)  ;-- Always restart at the top
    if not l_Row
        Break

    ;-- Delete row from ListView
    LV_Delete(l_Row)
    }

;-- Select if anything is in focus
if LV_GetNext(0,"Focused")
    LV_Modify(LV_GetNext(0,"Focused"),"+Select")

;-- Redraw on
GUIControl +Redraw,$OptionsGUI_NoteList
return



;*****************************************
;*                                       *
;*                  Edit                 *
;*    (OptionsGUI - Note List Editor)    *
;*                                       *
;*****************************************
OptionsGUI_NLE_Edit:
SetTimer %A_ThisLabel%,Off

;-- Set GUI default
gui %$OptionsGUI%:Default  ;-- Required to support independent threads

;-- Skip if nothing is selected
if not LV_GetCount("Selected")
    return

;;;;;RC:=LVM_ItemManagerGUI(23,hLV,Item,Column,Mode,"","","Edit " . LVM_GetColumnTitle(hLV,Column),"Mouse (Example Title)")
RC :=LVM_ItemManagerGUI($OptionsGUI
    ,$OptionsGUI_hNoteList
    ,LVM_GetNext($OptionsGUI_hNoteList,-1,"Selected")   ;-- Item
    ,0                                                  ;-- Column
    ,"Edit"                                             ;-- Mode
    ,"wc65 r7 +WantReturn"                              ;-- Edit options
    ,""                                                 ;-- Handler
    ,"Edit Note")                                       ;-- Title
;;;;;    ,p_GBTitle=""                                  ;-- Groupbox Title
;;;;;    ,p_Position="Center")

if (RC=-2)  ;-- User cancelled
    return

;-- Populate Note (Detail)
LV_GetText($OptionsGUI_NLE_Detail,RC+1,1)
GUIControl,,$OptionsGUI_NLE_Detail,%$OptionsGUI_NLE_Detail%
return


;*****************************************
;*                                       *
;*                  Help                 *
;*    (OptionsGUI - Note List Editor)    *
;*                                       *
;*****************************************
OptionsGUI_NLE_Help:
$HelpFile :=$HelpFile_NLE
$HelpTitle:="Note List Editor Help"
gosub HelpGUI
return


;*****************************************
;*                                       *
;*                 Move                  *
;*    (OptionsGUI - Note List Editor)    *
;*                                       *
;*****************************************
OptionsGUI_NLE_MoveBottom:
OptionsGUI_NLE_MoveDown:
OptionsGUI_NLE_MoveTop:
OptionsGUI_NLE_MoveUp:

;;;;;gui %$OptionsGUI%:Default
;;;;;    ;-- Required for calls from multiple threads

;-- Set focus
;   Note: This command is not needed but it does improves the usability and
;   consistency of the "Move" command when the buttons are used to move items
;   instead of keyboard shortcuts or the context menu.
GUIControl %$OptionsGUI%:Focus,$OptionsGUI_NoteList

;-- Move if possible
if not LVM_MoveItem($OptionsGUI_hNoteList,"Selected",SubStr(A_ThisLabel,20))
    {
    SoundPlay *-1  ;-- System default sound
    return
    }

;-- Ensure selected item is visible
if A_ThisLabel Contains Up,Top
    LVM_EnsureVisible($OptionsGUI_hNoteList,LVM_GetNext($OptionsGUI_hNoteList,-1))
 else
    if A_ThisLabel Contains Down,Bottom
        LVM_EnsureVisible($OptionsGUI_hNoteList,LVM_GetLast($OptionsGUI_hNoteList,"Selected"))

return


;*****************************************
;*                                       *
;*                  Sort                 *
;*    (OptionsGUI - Note List Editor)    *
;*                                       *
;*****************************************
OptionsGUI_NLE_Sort:
OptionsGUI_NLE_SortDesc:

;-- Set GUI default
gui %$OptionsGUI%:Default

;-- Set the Note List Editor ListView control as the default
;   Note: This is unnecessary (for now) but remains for completeness and in case
;   another ListView control is added in the future.
gui ListView,$OptionsGUI_NoteList

;;;;;;-- Set focus
;;;;;;   Note: This command is not needed but it does improves the usability and
;;;;;;   consistency of the "Move" command when the buttons are used to move items
;;;;;;   instead of keyboard shortcuts or the context menu.
;;;;;GUIControl %$OptionsGUI%:Focus,$OptionsGUI_NoteList

;-- Sort
if A_ThisLabel Contains Desc
    LV_ModifyCol(1,"SortDesc")
 else
    LV_ModifyCol(1,"Sort")

;-- Ensure the selected item is visible
LVM_EnsureVisible($OptionsGUI_hNoteList,LVM_GetNext($OptionsGUI_hNoteList,-1))
return

;**********************
;*                    *
;*     Save button    *
;*    (OptionsGUI)    *
;*                    *
;**********************
OptionsGUI_SaveButton:

;-- Attach any messages to the current GUI
gui +OwnDialogs

;-- Collect form variables
gui Submit,NoHide

;[============================]
;[  Check for reload changes  ]
;[============================]
if ($Font<>$OptionsGUI_Font
or  $FontOptions<>$OptionsGUI_FontOptions
or  $BR_DefaultTray<>$OptionsGUI_BR_DefaultTray
or  $BR_EnableHotkey<>$OptionsGUI_BR_EnableHotkey
or  $BR_Hotkey<>$OptionsGUI_BR_Hotkey
or  $RL_DefaultTray<>$OptionsGUI_RL_DefaultTray
or  $RL_EnableHotkey<>$OptionsGUI_RL_EnableHotkey
or  $RL_Hotkey<>$OptionsGUI_RL_Hotkey
or  $TTSVoice<>$OptionsGUI_TTSVoice
or  $TTSPriority<>$OptionsGUI_TTSPriority-1)
    $Reload:=True

;[====================]
;[  Program shortcut  ]
;[====================]
if A_IsCompiled
    {
    ;-- Create shortcut if it doesn't already exist
    if $OptionsGUI_StartProgramOnStartup
        {
        IfNotExist %A_StartUp%\%$ScriptName%.lnk
            FileCreateShortcut
                ,%A_ScriptFullPath%                             ;-- Target
                ,%A_StartUp%\%$ScriptName%.lnk                  ;-- LinkFile
                ,%A_WorkingDir%                                 ;-- WorkingDir
        }
     else
        {
        ;-- Remove shortcut if it exists
        IfExist %A_StartUp%\%$ScriptName%.lnk
            FileDelete %A_StartUp%\%$ScriptName%.lnk
        }
    }

;[===========================]
;[  Update global variables  ]
;[===========================]
;-----------
;-- General
;-----------
$Font             :=$OptionsGUI_Font
$FontOptions      :=$OptionsGUI_FontOptions
$PlayAlarmSound   :=$OptionsGUI_PlayAlarmSound
$PlayAlarmNagSound:=$OptionsGUI_PlayAlarmNagSound
$NagInterval      :=$OptionsGUI_NagInterval
if ($NagInterval<10)
    $NagInterval:=10

if ($NagInterval>999)
    $NagInterval:=999

;-----------
;-- Windows
;-----------
$BR_DefaultTray :=$OptionsGUI_BR_DefaultTray
$BR_EnableHotkey:=$OptionsGUI_BR_EnableHotkey
$BR_Hotkey      :=$OptionsGUI_BR_Hotkey

$RL_DefaultTray :=$OptionsGUI_RL_DefaultTray
$RL_EnableHotkey:=$OptionsGUI_RL_EnableHotkey
$RL_Hotkey      :=$OptionsGUI_RL_Hotkey
$RL_SavePos     :=$OptionsGUI_RL_SavePos

;---------
;-- Notes
;---------
;-- Rebuild $NoteList
$NoteList:=""
Loop % LV_GetCount()
    {
    ;-- Get text
    LV_GetText($Text,A_Index,1)

    ;-- Drop if blank
    if $Text is Space
        Continue

    ;-- Add to the list
    $NoteList.=(StrLen($NoteList) ? $GUIDelimiter:"") . $Text
    }

;----------
;-- Snooze
;----------
;-- Clean up list
$SnoozeDDL:=CleanUpList($OptionsGUI_SnoozeDDL)

;-- Replace NL characters with $GUIDelimiter characters
StringReplace $SnoozeDDL,$SnoozeDDL,`n,%$GUIDelimiter%,All

;-------
;-- TTS
;-------
$SpeakOnAlarm:=$OptionsGUI_SpeakOnAlarm
$TTSVoice    :=$OptionsGUI_TTSVoice
$TTSPriority :=$OptionsGUI_TTSPriority-1

;[=====================]
;[  Prompt to reload?  ]
;[=====================]
if $Reload
    {
    MsgBox
        ,0x31   ;-- 0x30 ("!" icon) + 0x1 (OK/Cancel buttons)
        ,Restart required,
           (ltrim join`s
            Some of the changes made require that the program be
            restarted.  Don't worry, all active reminders will be
            saved.   `n`nPress OK to proceed.  Press Cancel to restart
            later.  %A_Space%
           )

    IfMsgBox OK
        {
        ;-- Save changes
        gosub SaveConfiguration

        ;-- Reload script
        Reload
        return
        }
    }

;-- Shut down window
gosub OptionsGUI_Close
return


;**********************
;*                    *
;*         Tab        *
;*    (OptionsGUI)    *
;*                    *
;**********************
OptionsGUI_Tab:
GUIControlGet $OptionsGUI_Tab,,$OptionsGUI_Tab  ;-- Collect the current tab
return


;*****************************
;*                           *
;*    Text-To-Speech Help    *
;*        (OptionsGUI)       *
;*                           *
;*****************************
OptionsGUI_TTSHelp:
$HelpFile :=$HelpFile_TTS
$HelpTitle:="Text-To-Speech Help"
gosub HelpGUI
return



;***********************
;*                     *
;*    Close up shop    *
;*    (OptionsGUI)     *
;*                     *
;***********************
OptionsGUI_Escape:
OptionsGUI_Close:

;-- If the help window is still open, close it before proceeding
;   Note: This will automatically trigger the "Close" routine for the help
;   window.
IfWinExist ahk_id %hHelpGUI%
    {
    WinClose ahk_id %hHelpGUI%

    ;-- Allow the "Close" routine to complete
    Sleep 1
    }

;-- Save changes
gosub SaveConfiguration
    ;-- Note: The current configuration is saved regardless of whether changes
    ;   were made or not.  This is to ensure that the the last tab position is
    ;   saved.

;-- Destroy window so that it can be used again
gui Destroy
return



;******************************
;*                            *
;*                            *
;*           Hotkeys          *
;*        (OptionsGUI)        *
;*                            *
;*                            *
;******************************
#IfWinActive ahk_group $OptionsGUI_Group

~Insert::
gui %$OptionsGUI%:Default
GUIControlGet $Control,FocusV
if ($Control="$OptionsGUI_NoteList")
    gosub OptionsGUI_NLE_Add

return


~Enter::
~NumpadEnter::
gui %$OptionsGUI%:Default
GUIControlGet $Control,FocusV
if ($Control="$OptionsGUI_NoteList")
    gosub OptionsGUI_NLE_Edit

return


~Delete::
gui %$OptionsGUI%:Default
GUIControlGet $Control,FocusV
if ($Control="$OptionsGUI_NoteList")
    gosub OptionsGUI_NLE_Delete

return


!Up::
^!Up::
gui %$OptionsGUI%:Default
GUIControlGet $Control,FocusV
if ($Control="$OptionsGUI_NoteList")
    if A_ThisHotkey Contains ^
        gosub OptionsGUI_NLE_MoveTop
     else
        gosub OptionsGUI_NLE_MoveUp

return


!Down::
^!Down::
gui %$OptionsGUI%:Default
GUIControlGet $Control,FocusV
if ($Control="$OptionsGUI_NoteList")
    if A_ThisHotkey Contains ^
        gosub OptionsGUI_NLE_MoveBottom
     else
        gosub OptionsGUI_NLE_MoveDown

return


~F2::
gui %$OptionsGUI%:Default

GUIControlGet $Control,FocusV
if ($Control="$OptionsGUI_NoteList")
    gosub OptionsGUI_NLE_Edit

return
#IfWinActive


;*****************
;*               *
;*    HelpGUI    *
;*               *
;*****************
HelpGUI:

;[=================================]
;[            Build GUI            ]
;[  (If it doesn't already exist)  ]
;[=================================]
IfWinNotExist ahk_id %hHelpGUI%
    {
    ;-- Set GUI default
    gui %$HelpGUI%:Default

    ;-- Give ownership to parent GUI
    gui +Owner%$OptionsGUI%
        ;-- Programming note: Ownership assignment must be be performed before
        ;   any other GUI commands.

    ;-- Identify window handle
    gui %$HelpGUI%:+LastFound
    WinGet hHelpGUI,ID
    GroupAdd $HelpGUI_Group,ahk_id %hHelpGUI%

    ;-- GUI options
    gui Margin,0,0
    gui -DPIScale +LabelHelpGUI_ +Resize   ; -MinimizeBox +ToolWindow

    ;-- Add web browser control
    gui Add
       ,ActiveX
       ,% ""
            . "hWnd$HelpGUI_hATLWin "
            . "vHelpGUIWB "
       ,Shell.Explorer

    ;[============]
    ;[  Show it!  ]
    ;[============]
    gui Show,w600 h350,%A_Space%
    Sleep 1
        ;-- Allow for the Size routine to fire.  Note: Without this sleep, the
        ;   Sizeroutine usually does not fire when the window is initially
        ;   positioned.
    }

;-- Set/Update title
gui %$HelpGUI%:Show,,%$HelpTitle%

;-- Populate web browser control
HelpGUIWB.Navigate("file:///" . $HelpFile)
return


HelpGUI_Size:
;-- Minimize?
if (A_EventInfo=1)
    {
    gui Restore
    return
    }

;-- Programming note: This window is usually shown without a MinimizeBox button
;   but the user can still manually attempt to minimize the window.  This code
;   is in place to immediate restore the window if the user attempts to minimize
;   it.

;;;;;;-- Restore from maximize?
;;;;;if (A_EventInfo=0 and $HelpGUI_Maximized)
;;;;;    if ($PVSmartNavigate and Edit_GetFirstVisibleLine(hEdit)>0)
;;;;;        SetTimer HelpGUI_Refresh,1

;-- Maximize?
$HelpGUI_Maximized:=(A_EventInfo=2) ? True:False

;-- Resize web browser control
DetectHiddenWindows On
WinMove ahk_id %$HelpGUI_hATLWin%,,0,0,A_GUIWidth,A_GUIHeight
DetectHiddenWindows Off
return


HelpGUI_Close:
HelpGUI_Escape:

;-- If open, close the IE Find dialog
IfWinExist ahk_ID %$IE_hFind%
    WinClose ahk_ID %$IE_hFind%

;-- Restore if maximized
if $HelpGUI_Maximized
    gui %$HelpGUI%:Restore

;-- Destroy the window so that it can be recreated if/when needed
gui %$HelpGUI%:Destroy
return


;*******************
;*                 *
;*     Hotkeys     *
;*    (HelpGUI)    *
;*                 *
;*******************
;-- Begin #IfWinActive directive
#IfWinActive ahk_group $HelpGUI_Group

F5:: HelpGUIWB.Refresh2(REFRESH_NORMAL)
^F5::HelpGUIWB.Refresh2(REFRESH_COMPLETELY)
+F5::HelpGUIWB.Refresh2(REFRESH_COMPLETELY)

F11::
if $HelpGUI_Maximized
    gui %$HelpGUI%:Restore
 else
    gui %$HelpGUI%:Maximize

return

^a:: HelpGUIWB.ExecWB(OLECMDID_SELECTALL,OLECMDEXECOPT_DODEFAULT)
^c:: HelpGUIWB.ExecWB(OLECMDID_COPY,OLECMDEXECOPT_DODEFAULT)

^f::
HelpGUIWB.ExecWB(OLECMDID_FIND,OLECMDEXECOPT_PROMPTUSER)

;-- If possible, collect hWnd
WinWaitActive Find,,1
if not ErrorLevel
    WinGet $IE_hFind,ID,A

return

^p:: HelpGUIWB.ExecWB(OLECMDID_PRINT,OLECMDEXECOPT_DODEFAULT)
^!p::HelpGUIWB.ExecWB(OLECMDID_PRINTPREVIEW,OLECMDEXECOPT_DODEFAULT)
^r:: HelpGUIWB.Refresh2(REFRESH_NORMAL)
return

;-- End #IfWinActive directive
#IfWinActive
;-------------------------------------------------------------------------------
;-------------------------------------------------------------------------------
;-------------------------------------------------------------------------------
;-------------------------------------------------------------------------------
;-------------------------------------------------------------------------------
;----------------------------- End OptionsGUI Stuff ----------------------------
;-------------------------------------------------------------------------------

