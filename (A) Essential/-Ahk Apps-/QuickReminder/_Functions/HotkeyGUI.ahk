;-----------------------------
;
; Function: HotkeyGUI v0.6.1
;
; Description:
;
;   Displays a dialog that will allow the user to select a hotkey without using
;   the keyboard.  See the "Processing and Usage Notes" section for more
;   information.
;
; Parameters:
;
;   p_Owner - The GUI owner of the HotkeyGUI window. [Optional] The default is
;       0 (no owner).  If not defined, the AlwaysOnTop attribute is added to the
;       HotkeyGUI window to make sure that the window is not lost.
;
;   p_Hotkey - The default hotkey value. [Optional] The default is blank.  To
;       only preselect modifiers and/or optional attributes, enter only the
;       associated characters.  For example, to only have the Ctrl and Shift
;       modifiers set as the default, enter "^+".
;
;   p_Limit - Hotkey limit. [Optional] The default is 0.  See the "Hotkey
;       Limits" section below for more information.
;
;   p_OptionalAttrib - Optional hotkey attributes. [Optional]  The default is
;       FALSE.  If set to TRUE, all items in the Optional Attributes group are
;       enabled and the user is allowed to add or remove optional attributes.
;
;   p_Title - Window title. [Optional]  The default is the current script name
;       (sans the extention) plus "Select Hotkey".
;
; Returns:
;
;   If the function ends after the user has selected a valid key and the
;   "Accept" button is pressed, the selected key in the standard AutoHotkey
;   hotkey format is returned and ErrorLevel is set to 0.  Example: Hotkey=^a
;   ErrorLevel=0
;
;   If the HotkeyGUI window is canceled (Cancel button, Close button, or Escape
;   key), the original hotkey value (p_Hotkey) is returned and Errorlevel is set
;   to 1.
;
;   If the function is unable to create a HotkeyGUI window for any reason,
;   the original hotkey value (p_Hotkey) is returned and ErrorLevel is set to
;   the word FAIL.
;
; Calls To Other Functions:
;
; * Fnt [Library]
; * MoveChildWindow
; * WinGetPosEx (called from MoveChildWindow)
;
; Processing And Usage Notes:
;
; Stuff to know...
;
;    *  The function does not return until the HotkeyGUI window is closed
;       (Accept or Cancel).
;
;    *  A shift-only key (Ex: ~!@#$%^&*()_+{}|:"<>?) cannot be directly selected
;       as a key by this function.  To use a shift-only key, select the Shift
;       modifier and then select the non-shift version of the key.  For example,
;       to set the "(" key as a hotkey, select the Shift modifier and then
;       select the "9" key.  The net result is the "(" key.  In addition,
;       shift-only keys are not supported as values for the p_Hotkey parameter
;       as a default hotkey.  If a shift-only key is used, no default key will
;       be selected.
;
;    *  To resolve a minor AutoHotkey inconsistency, the "Pause" and the "Break"
;       keys are automatically converted to the "CtrlBreak" key if the Ctrl
;       modifier is selected.  The "CtrlBreak" key is automatically converted to
;       the "Pause" key if the Ctrl modifier is not selected.
;
; Hotkey Limits:
;
;   The p_Limit parameter allows the developer to restrict the types of keys
;   that are selected.  The following limit values are available:
;
;       (start code)
;       Limit   Decimal Description
;       -----   ------- -----------
;       0x1     1       Prevent unmodified keys
;       0x2     2       Prevent Shift-only keys
;       0x4     4       Prevent Ctrl-only keys
;       0x8     8       Prevent Alt-only keys
;       0x10    16      Prevent Win-only keys
;       0x20    32      Prevent Shift-Ctrl keys
;       0x40    64      Prevent Shift-Alt keys
;       0x80    128     Prevent Shift-Win keys
;       0x100   256     Prevent Shift-Ctrl-Alt keys
;       0x200   512     Prevent Shift-Ctrl-Win keys
;       0x400   1024    Prevent Shift-Win-Alt keys
;       (end)
;
;   To use a limit, enter the sum of one or more of these limit values.  For
;   example, a limit value of 1 will prevent unmodified keys from being used.
;   A limit of 31 (1 + 2 + 4 + 8 + 16) will require that at least two modifier
;   keys be used.
;
; Hotkey Support:
;
;   AutoHotkey is a very robust program and can accept hotkey definitions in an
;   multitude of formats.  Unfortunately, this function is not that robust and
;   there are a couple of important limitations:
;
;    1. The p_Limit parameter restricts the type of keys that can be supported.
;       For this reason, the following keys are not supported:
;
;        * *Modifier keys* (as hotkeys). Example: Alt, Shift, LWin, etc.
;        * *Joystick keys*. Example: Joy1, Joy2, etc.
;        * *Custom combinations*. Example: Numpad0 & Numpad1.
;
;    2.  Shift-only keys (Ex: "~","!","@","#",etc.) are not supported.  See the
;       "Processing and Usage Notes" section for more information.
;
; Remarks:
;
;   The function returns immediately (ErrorLevel is set to the word FAIL) if it
;   is unable to create a HotkeyGUI window.  This error can occur if a HotkeyGUI
;   window is already open.  For this and similar errors, the function dumps
;   developer-friendly messages to the debugger.  Use a debugger or debug viewer
;   to see the messages.
;
; Programming Notes:
;
;   To keep the code as friendly as possible, static variables (in lieu of
;   global variables) are used whenever a GUI object needs a variable.  Object
;   variables are defined so that a single "gui Submit" command can be used to
;   collect the GUI values instead of having to execute a "GUIControlGet"
;   command on every GUI control.  For the few GUI objects that are
;   programmatically updated, the ClassNN (class name and instance number of the
;   object  Ex: Static4) is used.
;
;   Important: Any changes to the GUI (additions, deletions, etc.) may change
;   the ClassNN of objects that are updated.  Use Window Spy (or similar
;   program) to identify any changes.
;
;-------------------------------------------------------------------------------
HotkeyGUI(p_Owner="",p_Hotkey="",p_Limit=0,p_OptionalAttrib=False,p_Title="")
    {
    Static Dummy4110

          ;-- Static 
          ,s_GUI:=0
                ;-- This variable stores the currently active GUI.  If not zero
                ;   when entering the function, the GUI is currently showing.

          ,s_StartGUI:=53
                ;-- Default starting GUI window number for HotkeyGUI window.
                ;   Change if desired.

          ;-- Buttons
          ,s_HotkeyClassNN         :="Edit1"
          ,s_HKDescClassNN         :="Static3"
          ,s_LeftPairOptionClassNN :="Button9"
          ,s_RightPairOptionClassNN:="Button10"
          ,s_AcceptButtonClassNN   :="Button18"
          ,s_KeyClassNN            :="ListBox1"

    ;[=================]
    ;[  Already open?  ]
    ;[=================]
    if s_GUI
        {
        outputdebug,
           (ltrim join`s
            End Func: %A_ThisFunc% -
            A %A_ThisFunc% window already exists.  Errorlevel=FAIL
           )

        Errorlevel:="FAIL"
        Return p_Hotkey
        }

    ;[==============]
    ;[  Initialize  ]
    ;[==============]
    SplitPath A_ScriptName,,,,l_ScriptName
    l_ErrorLevel:=0

    ;-------------
    ;-- Key lists
    ;-------------
    ;-- Standard keys
    l_StandardKeysList=
       (ltrim join|
        A|B|C|D|E|F|G|H|I|J|K|L|M|N|O|P|Q|R|S|T|U|V|W|X|Y|Z
        0|1|2|3|4|5|6|7|8|9|0
        ``|-|=|[|]|`\|;
        '|,|.|/
        Space
        Tab
        Enter
        Escape
        Backspace
        Delete
        ScrollLock
        CapsLock
        NumLock
        PrintScreen
        CtrlBreak
        Pause
        Break
        Insert
        Home
        End
        PgUp
        PgDn
        Up
        Down
        Left
        Right
       )

    ;-- Function keys
    l_FunctionKeysList=
       (ltrim join|
        F1|F2|F3|F4|F5|F6|F7|F8|F9|F10
        F11|F12|F13|F14|F15|F16|F17|F18|F19|F20
        F21|F22|F23|F24
       )

    ;-- Numpad
    l_NumpadKeysList=
       (ltrim join|
        NumLock
        NumpadDiv
        NumpadMult
        NumpadAdd
        NumpadSub
        NumpadEnter
        NumpadDel
        NumpadIns
        NumpadClear
        NumpadUp
        NumpadDown
        NumpadLeft
        NumpadRight
        NumpadHome
        NumpadEnd
        NumpadPgUp
        NumpadPgDn
        Numpad0
        Numpad1
        Numpad2
        Numpad3
        Numpad4
        Numpad5
        Numpad6
        Numpad7
        Numpad8
        Numpad9
        NumpadDot
       )

    ;-- Mouse
    l_MouseKeysList=
       (ltrim join|
        LButton
        RButton
        MButton
        WheelDown
        WheelUp
        XButton1
        XButton2
       )

    ;-- Multimedia
    l_MultimediaKeysList=
       (ltrim join|
        Browser_Back
        Browser_Forward
        Browser_Refresh
        Browser_Stop
        Browser_Search
        Browser_Favorites
        Browser_Home
        Volume_Mute
        Volume_Down
        Volume_Up
        Media_Next
        Media_Prev
        Media_Stop
        Media_Play_Pause
        Launch_Mail
        Launch_Media
        Launch_App1
        Launch_App2
       )

    ;-- Special
    l_SpecialKeysList:="Help|Sleep"

    ;[==================]
    ;[    Parameters    ]
    ;[  (Set defaults)  ]
    ;[==================]
    ;-- Owner
    p_Owner=%p_Owner%  ;-- AutoTrim
    if p_Owner is not Integer
        p_Owner:=0
     else
        if p_Owner not Between 1 and 99
            p_Owner:=0

    ;-- Owner window exists?
    if p_Owner
        {
        gui %p_Owner%:+LastFoundExist
        IfWinNotExist
            {
            outputdebug,
               (ltrim join`s
                Function: %A_ThisFunc% - 
                Owner window not found.  p_Owner=%p_Owner%
               )

            p_Owner:=0
            }
        }

    ;-- Default hotkey
    l_Hotkey=%p_Hotkey%  ;-- AutoTrim

    ;-- Limit
    if p_Limit is not Integer
        p_Limit:=0
     else
        if p_Limit not between 0 and 2047
            p_Limit:=0

    ;-- Title
    p_Title=%p_Title%  ;-- AutoTrim
    if p_Title is Space
        p_Title:=l_ScriptName . " - Select Hotkey"
     else
        {
        ;-- Append to script name if p_title begins with "++"?
        if (SubStr(p_Title,1,2)="++")
            {
            StringTrimLeft p_Title,p_Title,2
            p_Title:=l_ScriptName . A_Space . p_Title
            }
        }

    ;[==============================]
    ;[     Find available window    ]
    ;[  (Starting with s_StartGUI)  ]
    ;[==============================]
    s_GUI:=s_StartGUI
    Loop
        {
        ;-- Window available?
        gui %s_GUI%:+LastFoundExist
        IfWinNotExist
            Break

        ;-- Nothing available?
        if (s_GUI=99)
            {
            outputdebug,
               (ltrim join`s
                End Func: %A_ThisFunc% -
                Unable to create a %A_ThisFunc% window.  GUI windows 
                %s_StartGUI% to 99 are already in use.  %A_Space%
               )
    
            s_GUI:=0
            ErrorLevel:="FAIL"
            Return p_Hotkey
            }

        ;-- Increment window
        s_GUI++
        }

    ;[=============]
    ;[  Build GUI  ]
    ;[=============]
    ;-- Establish initial font characteristics
    hFont:=0  ;-- Default GUI font
    Fnt_GetDefaultGUIMargins(hFont,l_MarginX,l_MarginY,True)
    l_MarginX:=l_MarginY
    l_FontH  :=Fnt_GetFontHeight(hFont)

    ;-- Assign ownership
    if p_Owner
        {
        gui %p_Owner%:+Disabled      ;-- Disable Owner window
        gui %s_GUI%:+Owner%p_Owner%  ;-- Set ownership
        }
     else
        gui %s_GUI%:+Owner           ;-- Give ownership to the script window

    ;-- GUI options
    gui %s_GUI%:Margin,%l_MarginX%,%l_MarginY%
    gui %s_GUI%:-MinimizeBox +LabelHotkeyGUI_
    if not p_Owner
        gui %s_GUI%:+AlwaysOnTop

    ;-- Establish the width of the small groupboxes
    ;   Note: The large group box is this width times 2
    Fnt_DialogTemplateUnits2Pixels(hFont,76,0,l_GroupBoxW)
        ;-- Enough space for ~19 average characters of the current font

    ;---------------
    ;-- GUI objects
    ;---------------
    ;-- Modifiers
    Static HG_ModifierGB
    gui %s_GUI%:Add                                                 ;-- Button1
       ,GroupBox
       ,% ""
            . "xm ym "
            . "w" . l_GroupBoxW . A_Space
                    ;-- The final height is determined later
            . "vHG_ModifierGB "
       ,Modifier

    Static HG_CtrlModifier
    gui %s_GUI%:Add                                                 ;-- Button2
       ,CheckBox
       ,% ""
            . "xp+" . l_MarginX . A_Space
            . "yp+" . Round(l_FontH*1.2) . A_Space
            . "Section "
            . "vHG_CtrlModifier "
            . "gHotkeyGUI_UpdateHotkey "
       ,Ctrl

    Static HG_ShiftModifier
    gui %s_GUI%:Add                                                 ;-- Button3
       ,CheckBox
       ,% ""
            . "xs "
            . "vHG_ShiftModifier "
            . "gHotkeyGUI_UpdateHotkey "
       ,Shift

    Static HG_WinModifier
    gui %s_GUI%:Add                                                 ;-- Button4
       ,CheckBox
       ,% ""
            . "xs "
            . "vHG_WinModifier "
            . "gHotkeyGUI_UpdateHotkey "
       ,Win

    Static HG_AltModifier
    gui %s_GUI%:Add                                                 ;-- Button5
       ,CheckBox
       ,% ""
            . "xs "
            . "vHG_AltModifier "
            . "gHotkeyGUI_UpdateHotkey "
       ,Alt

    ;-- Optional Attributes
    Static HG_OptionalAttributesGB
    gui %s_GUI%:Add                                                 ;-- Button6
       ,GroupBox
       ,% ""
            . "xm+" . l_GroupBoxW . A_Space
            . "ym  "
            . "w" . l_GroupBoxW . A_Space
                    ;-- The final height is determined later
            . "vHG_OptionalAttributesGB "
       ,Optional Attributes

    Static HG_NativeOption
    gui %s_GUI%:Add                                                 ;-- Button7
       ,CheckBox
       ,% ""
            . "xp+" . l_MarginX . A_Space
            . "yp+" . Round(l_FontH*1.2) . A_Space
            . "Disabled "
            . "Section "
            . "vHG_NativeOption "
            . "gHotkeyGUI_UpdateHotkey "
       ,~ (Native)

    Static HG_WildcardOption
    gui %s_GUI%:Add                                                 ;-- Button8
       ,CheckBox
       ,% ""
            . "xs "
            . "Disabled "
            . "vHG_WildcardOption "
            . "gHotkeyGUI_UpdateHotkey "
       ,*  (Wildcard)

    Static HG_LeftPairOption
    gui %s_GUI%:Add                                                 ;-- Button9
       ,CheckBox
       ,% ""
            . "xs "
            . "Disabled "
            . "vHG_LeftPairOption "
            . "gHotkeyGUI_LeftPair "
       ,< (Left pair only)

    Static HG_RightPairOption
    gui %s_GUI%:Add                                                 ;-- Button10
       ,CheckBox
       ,% ""
            . "xs "
            . "Disabled "
            . "vHG_RightPairOption "
            . "gHotkeyGUI_RightPair "
       ,> (Right pair only)

    ;-- Enable "Optional Attributes"?
    if p_OptionalAttrib
        {
        GUIControl %s_GUI%:Enable,HG_NativeOption
        GUIControl %s_GUI%:Enable,HG_WildcardOption
        GUIControl %s_GUI%:Enable,HG_LeftPairOption
        GUIControl %s_GUI%:Enable,HG_RightPairOption
        }

    ;-- Resize the Modifier and Optional Attributes group boxes
    GUIControlGet $Group1Pos,%s_GUI%:Pos,HG_OptionalAttributesGB
    GUIControlGet $Group2Pos,%s_GUI%:Pos,HG_RightPairOption
    GUIControl
        ,%s_GUI%:Move
        ,HG_ModifierGB
        ,% "h" . ($Group2PosY-$Group1PosY)+$Group2PosH+l_MarginY

    GUIControl
        ,%s_GUI%:Move
        ,HG_OptionalAttributesGB
        ,% "h" . ($Group2PosY-$Group1PosY)+$Group2PosH+l_MarginY

    ;-- Keys
    YPos:=($Group2PosY-$Group1PosY)+$Group2PosH+(l_MarginY*2)
    Static HG_KeysGB
    gui %s_GUI%:Add                                                 ;-- Button11
       ,GroupBox
       ,% ""
            . "xm "
            . "y" . YPos . A_Space
            . "w" . l_GroupBoxW*2 . A_Space
            . "h180 "
            . "vHG_KeysGB "
       ,Keys

    Static HG_StandardKeysView
    gui %s_GUI%:Add                                                 ;-- Button12
       ,Radio
       ,% ""
            . "xp+" . l_MarginX . A_Space
            . "yp+" . Round(l_FontH*1.2) . A_Space
            . "Checked "
            . "Section "
            . "vHG_StandardKeysView "
            . "gHotkeyGUI_UpdateKeyList "
       ,Standard

    Static HG_FunctionKeysView
    gui %s_GUI%:Add                                                 ;-- Button13
       ,Radio
       ,% ""
            . "xs "
            . "vHG_FunctionKeysView "
            . "gHotkeyGUI_UpdateKeyList "
       ,Function keys

    Static HG_NumpadKeysView
    gui %s_GUI%:Add                                                 ;-- Button14
       ,Radio
       ,% ""
            . "xs "
            . "vHG_NumpadKeysView "
            . "gHotkeyGUI_UpdateKeyList "
       ,Numpad

    Static HG_MouseKeysView
    gui %s_GUI%:Add                                                 ;-- Button15
       ,Radio
       ,% ""
            . "xs "
            . "vHG_MouseKeysView "
            . "gHotkeyGUI_UpdateKeyList "
       ,Mouse

    Static HG_MultimediaKeysView
    gui %s_GUI%:Add                                                 ;-- Button16
       ,Radio
       ,% ""
            . "xs "
            . "vHG_MultimediaKeysView "
            . "gHotkeyGUI_UpdateKeyList "
       ,Multimedia

    Static HG_SpecialKeysView
    gui %s_GUI%:Add                                                 ;-- Button17
       ,Radio
       ,% ""
            . "xs "
            . "vHG_SpecialKeysView "
            . "gHotkeyGUI_UpdateKeyList "
       ,Special

    ;-- Establish xPos and Width of the HK_Key object
    l_xsPos :=Fnt_GetStringWidth(hFont,"Function Keysxxxxxx")
    l_KeyLBW:=l_GroupBoxW*2-(l_xsPos+(l_MarginX*2))

    Static HG_Key
    gui %s_GUI%:Add
       ,ListBox                                                     ;-- ListBox1
       ,% ""
            . "xs+" . l_xsPos . A_Space
            . "ys "
            . "w" . l_KeyLBW . A_Space
            . "r9 "
            . "vHG_Key "
            . "gHotkeyGUI_UpdateHotkey "

    ;-- Set initial values
    gosub HotkeyGUI_UpdateKeyList

    ;-- Resize the Keys group box
    GUIControlGet $Group1Pos,%s_GUI%:Pos,HG_KeysGB
    GUIControlGet $Group2Pos,%s_GUI%:Pos,HG_Key
    GUIControl
        ,%s_GUI%:Move
        ,HG_KeysGB
        ,% "h" . ($Group2PosY-$Group1PosY)+$Group2PosH+l_MarginY

    ;-- Establish the disposition of the objects to follow
    YPos+=($Group2PosY-$Group1PosY)+$Group2PosH+(l_MarginY*2)
    l_PromptW:=Fnt_GetStringWidth(hFont,"Hotkey:x")
    l_FieldW :=(l_GroupBoxW*2)-l_PromptW

    ;-- Hotkey display
    gui %s_GUI%:Add                                                 ;-- Static2
       ,Text
       ,% ""
            . "xm "
            . "y" . YPos . A_Space
            . "w" . l_PromptW
       ,Hotkey:

    gui %s_GUI%:Add                                                 ;-- Edit1
       ,Edit
       ,% ""
            . "x+0 "
            . "w" . l_FieldW . A_Space
            . "+ReadOnly "

    gui %s_GUI%:Add                                                 ;-- Static2
       ,Text
       ,% ""
            . "xm y+2 "
            . "w" . l_PromptW . A_Space
       ,Desc:

    gui %s_GUI%:Add                                                 ;-- Static3
       ,Text       
       ,% ""
            . "x+0 "
            . "w" . l_FieldW . A_Space
            . "r2 "
            . "+ReadOnly "
       ,None

    ;-- Buttons
    Static HG_AcceptButton
    gui %s_GUI%:Add                                                 ;-- Button18
       ,Button
       ,% ""
            . "xm y+2 "
            . "Default "
            . "Disabled "
            . "vHG_AcceptButton "
            . "gHotkeyGUI_AcceptButton "
       ,%A_Space%    &Accept    %A_Space%
            ;-- Note: All characters are used to determine the button's W+H

    gui %s_GUI%:Add                                                 ;-- Button19
       ,Button
       ,% ""
            . "x+" . l_MarginX . A_Space
            . "wp hp "
            . "gHotkeyGUI_Close "
       ,Cancel

    ;[================]
    ;[  Set defaults  ]
    ;[================]
    if l_Hotkey is not Space
        {
        ;-- Modifiers and optional attributes
        Loop
            {
            l_FirstChar:=SubStr(l_Hotkey,1,1)
            if l_FirstChar in ^,+,#,!,~,*,<,>
                {
                if (l_FirstChar="^")
                    GUIControl %s_GUI%:,HG_CtrlModifier,1
                else if (l_FirstChar="+")
                    GUIControl %s_GUI%:,HG_ShiftModifier,1
                else if (l_FirstChar="#")
                    GUIControl %s_GUI%:,HG_WinModifier,1
                else if (l_FirstChar="!")
                    GUIControl %s_GUI%:,HG_AltModifier,1
                else  if (l_FirstChar="~")
                    GUIControl %s_GUI%:,HG_NativeOption,1
                else if (l_FirstChar="*")
                    GUIControl %s_GUI%:,HG_WildcardOption,1
                else if (l_FirstChar="<")
                    GUIControl %s_GUI%:,HG_LeftPairOption,1
                else if (l_FirstChar=">")
                    GUIControl %s_GUI%:,HG_RightPairOption,1
    
                ;-- On to the next
                StringTrimLeft l_Hotkey,l_Hotkey,1
                Continue
                }
    
            ;-- We're done here
            Break
            }
    
        ;-- Find key in key lists
        if l_Hotkey is not Space
            {
            ;-- Standard keys
            if InStr("|" . l_StandardKeysList . "|","|" . l_Hotkey . "|")
                GUIControl %s_GUI%:,HG_StandardKeysView,1
            ;-- Function keys
            else if InStr("|" . l_FunctionKeysList . "|","|" . l_Hotkey . "|")
                GUIControl %s_GUI%:,HG_FunctionKeysView,1
            ;-- Numpad keys
            else if InStr("|" . l_NumpadKeysList . "|","|" . l_Hotkey . "|")
                GUIControl %s_GUI%:,HG_NumpadKeysView,1
            ;-- Mouse keys
            else if InStr("|" . l_MouseKeysList . "|","|" . l_Hotkey . "|")
                GUIControl %s_GUI%:,HG_MouseKeysView,1
            ;-- Multimedia keys
            else if InStr("|" . l_MultimediaKeysList . "|","|" . l_Hotkey . "|")
                GUIControl %s_GUI%:,HG_MultimediaKeysView,1
            ;-- Special keys
            else if InStr("|" . l_SpecialKeysList . "|","|" . l_Hotkey . "|")
                GUIControl %s_GUI%:,HG_SpecialKeysView,1
    
            ;-- Update keylist and select it
            gosub HotkeyGUI_UpdateKeyList
            GUIControl %s_GUI%:ChooseString,HG_Key,%l_Hotkey%
            }

        ;-- Update Hotkey field and description
        gosub HotkeyGUI_UpdateHotkey
        }

    ;[=============]
    ;[  Set focus  ]
    ;[=============]
    GUIControl %s_GUI%:Focus,HG_AcceptButton
        ;-- Note: This only works when the Accept button is enabled

    ;[==================]
    ;[  Collect handle  ]
    ;[==================]
    gui %s_GUI%:+LastFound
    WinGet hHotkeyGUI,ID

    ;[===============]
    ;[  Show window  ]
    ;[===============]
    if p_Owner
        {
        ;-- Render but don't show
        gui %s_GUI%:Show,Hide,%p_Title%

        ;-- Move (center) and show window
        MoveChildWindow(p_Owner,hHotkeyGUI,"Show")
        }
     else
        gui %s_GUI%:Show,,%p_Title%

    ;[=====================]
    ;[  Loop until window  ]
    ;[      is closed      ]
    ;[=====================]
    WinWaitClose ahk_id %hHotkeyGUI%

    ;[====================]
    ;[  Return to sender  ]
    ;[====================]
    ErrorLevel:=l_ErrorLevel
    Return HG_HotKey  ;-- End of function



    ;*****************************
    ;*                           *
    ;*                           *
    ;*        Subroutines        *
    ;*        (HotkeyGUI)        *
    ;*                           *
    ;*                           *
    ;*****************************
    ;***********************
    ;*                     *
    ;*    Update Hotkey    *
    ;*                     *
    ;***********************
    HotkeyGUI_UpdateHotkey:

    ;-- Collect form values
    gui %s_GUI%:Submit,NoHide

    ;-- Enable/Disable Accept button
    if HG_Key
        GUIControl %s_GUI%:Enable,%s_AcceptButtonClassNN%
     else
        GUIControl %s_GUI%:Disable,%s_AcceptButtonClassNN%

    ;-- Substitute Pause|Break for CtrlBreak?
    if HG_Key in Pause,Break
        if HG_CtrlModifier
            HG_Key:="CtrlBreak"

    ;-- Substitute CtrlBreak for Pause (Break would work OK too)
    if (HG_Key="CtrlBreak")
        if not HG_CtrlModifier
            HG_Key:="Pause"

    ;[================]
    ;[  Build Hotkey  ]
    ;[================]
    ;-- Initialize
    HG_Hotkey:=""
    HG_HKDesc:=""

    ;-- Options
    HG_Hotkey.=HG_NativeOption    ? "~":""
    HG_Hotkey.=HG_WildcardOption  ? "*":""
    HG_Hotkey.=HG_LeftPairOption  ? "<":""
    HG_Hotkey.=HG_RightPairOption ? ">":""

    ;-- Modifiers
    if HG_CtrlModifier
        {
        HG_Hotkey.="^"
        HG_HKDesc.="Ctrl + "
        }

    if HG_ShiftModifier
        {
        HG_Hotkey.="+"
        HG_HKDesc.="Shift + "
        }

    if HG_WinModifier
        {
        HG_Hotkey.="#"
        HG_HKDesc.="Win + "
        }

    if HG_AltModifier
        {
        HG_Hotkey.="!"
        HG_HKDesc.="Alt + "
        }

    HG_Hotkey.=HG_Key
    HG_HKDesc.=HG_Key

    ;-- Update Hotkey and HKDesc fields
    GUIControl %s_GUI%:,%s_HotkeyClassNN%,%HG_Hotkey%
    GUIControl %s_GUI%:,%s_HKDescClassNN%,%HG_HKDesc%
    return


    ;**********************
    ;*                    *
    ;*    Pair options    *
    ;*                    *
    ;**********************
    HotkeyGUI_LeftPair:

    ;-- Deselect HG_RightPairOption
    GUIControl %s_GUI%:,%s_RightPairOptionClassNN%,0
    gosub HotkeyGUI_UpdateHotkey
    return


    HotkeyGUI_RightPair:

    ;-- Deselect HG_LeftPairOption
    GUIControl %s_GUI%:,%s_LeftPairOptionClassNN%,0
    gosub HotkeyGUI_UpdateHotkey
    return


    ;*************************
    ;*                       *
    ;*    Update Key List    *
    ;*                       *
    ;*************************
    HotkeyGUI_UpdateKeyList:

    ;-- Collect form values
    gui %s_GUI%:Submit,NoHide

    ;-- Standard
    if HG_StandardKeysView
        l_KeysList:=l_StandardKeysList
     else
        ;-- Function keys
        if HG_FunctionKeysView
            l_KeysList:=l_FunctionKeysList
         else
            ;-- Numpad
            if HG_NumpadKeysView
                l_KeysList:=l_NumpadKeysList
             else
                ;-- Mouse
                if HG_MouseKeysView
                    l_KeysList:=l_MouseKeysList
                 else
                    ;-- Multimedia
                    if HG_MultimediaKeysView
                        l_KeysList:=l_MultimediaKeysList
                     else
                        ;-- Special
                        if HG_SpecialKeysView
                            l_KeysList:=l_SpecialKeysList

    ;-- Update l_KeysList
    GUIControl %s_GUI%:-Redraw,%s_KeyClassNN%
    GUIControl %s_GUI%:,%s_KeyClassNN%,|%l_KeysList%
    GUIControl %s_GUI%:+Redraw,%s_KeyClassNN%

    ;--- Reset HG_Hotkey and HG_HKDesc
    HG_Key:=""
    gosub HotkeyGUI_UpdateHotkey
    return


    ;***********************
    ;*                     *
    ;*    Accept Button    *
    ;*                     *
    ;***********************
    HotkeyGUI_AcceptButton:

    ;-- (The following test is now redundant but it is retained as a fail-safe)
    ;-- Any key?
    if HG_Key is Space
        {
        gui %s_GUI%:+OwnDialogs
        MsgBox
            ,0x10  ;-- 0x10 (Error icon) + 0x0 (OK button)
            ,%p_Title%
            ,A key must be selected.  %A_Space%

        return
        }

    ;[===============]
    ;[  Limit tests  ]
    ;[===============]
    l_LimitMsg:=""

    ;--------------
    ;-- Unmodified
    ;--------------
    if p_Limit & 0x1
        if not (HG_CtrlModifier
            or  HG_ShiftModifier
            or  HG_WinModifier
            or  HG_AltModifier)
            l_LimitMsg=
               (ltrim join`s
                At least one modifier must be used.  Other restrictions
                may apply.
               )

    ;--------------
    ;-- Shift only
    ;--------------
    if p_Limit & 0x2
        if (HG_ShiftModifier
        and not (HG_CtrlModifier or HG_WinModifier or HG_AltModifier))
            l_LimitMsg:="SHIFT-only keys are not allowed."

    ;-------------
    ;-- Ctrl only
    ;-------------
    if p_Limit & 0x4
        if (HG_CtrlModifier
        and not (HG_ShiftModifier or HG_WinModifier or HG_AltModifier))
            l_LimitMsg:="CTRL-only keys are not allowed."

    ;------------
    ;-- Alt only
    ;------------
    if p_Limit & 0x8
        if (HG_AltModifier
        and not (HG_CtrlModifier or HG_ShiftModifier or HG_WinModifier))
            l_LimitMsg:="ALT-only keys are not allowed."

    ;------------
    ;-- Win only
    ;------------
    if p_Limit & 0x10
        if (HG_WinModifier
        and not (HG_CtrlModifier or HG_ShiftModifier or HG_AltModifier))
            l_LimitMsg:="WIN-only keys are not allowed."

    ;------------------------
    ;-- At least 2 modifiers
    ;------------------------
    if p_Limit & 0x1F
        if (HG_CtrlModifier+HG_ShiftModifier+HG_WinModifier+HG_AltModifier<2)
            l_LimitMsg=
               (ltrim join`s
                At least two modifiers must be used.  Other restrictions
                may apply.
               )

    ;--------------
    ;-- Shift+Ctrl
    ;--------------
    if p_Limit & 0x20
        if (HG_ShiftModifier and HG_CtrlModifier)
            l_LimitMsg:="SHIFT+CTRL keys are not allowed."

    ;-------------
    ;-- Shift+Alt
    ;-------------
    if p_Limit & 0x40
        if (HG_ShiftModifier and HG_AltModifier)
            l_LimitMsg:="SHIFT+ALT keys are not allowed."

    ;-------------
    ;-- Shift+Win
    ;-------------
    if p_Limit & 0x80
        if (HG_ShiftModifier and HG_WinModifier)
            l_LimitMsg:="SHIFT+WIN keys are not allowed."

    ;------------------
    ;-- Shift+Ctrl+Alt
    ;------------------
    if p_Limit & 0x100
        if (HG_ShiftModifier and HG_CtrlModifier and HG_AltModifier)
            l_LimitMsg:="SHIFT+CTRL+ALT keys are not allowed."

    ;------------------
    ;-- Shift+Ctrl+Win
    ;------------------
    if p_Limit & 0x200
        if (HG_ShiftModifier and HG_CtrlModifier and HG_WinModifier)
            l_LimitMsg:="SHIFT+CTRL+WIN keys are not allowed."

    ;-----------------
    ;-- Shift+Win+Alt
    ;-----------------
    if p_Limit & 0x400
        if (HG_ShiftModifier and HG_WinModifier and HG_AltModifier)
            l_LimitMsg:="SHIFT+WIN+ALT keys are not allowed."

    ;[====================]
    ;[  Display message?  ]
    ;[====================]
    if StrLen(l_LimitMsg)
        {
        ;-- Display message
        gui %s_GUI%:+OwnDialogs
        MsgBox
            ,0x10  ;-- 0x10 (Error icon) + 0x0 (OK button)
            ,%p_Title%
            ,%l_LimitMsg%  %A_Space%

        ;-- Send 'em back
        return
        }

    ;[==================]
    ;[  Ok, We're done  ]
    ;[   Shut it done   ]
    ;[==================]
    gosub HotkeyGUI_Exit
    return


    ;***********************
    ;*                     *
    ;*    Close up shop    *
    ;*                     *
    ;***********************
    HotkeyGUI_Escape:
    HotkeyGUI_Close:
    HG_Hotkey:=p_Hotkey
    l_ErrorLevel:=1


    HotkeyGUI_Exit:

    ;-- Enable Owner window
    if p_Owner
        gui %p_Owner%:-Disabled

    ;-- Destroy the HotkeyGUI window so that the window can be reused
    gui %s_GUI%:Destroy
    s_GUI:=0
    return  ;-- End of subroutines
    }
