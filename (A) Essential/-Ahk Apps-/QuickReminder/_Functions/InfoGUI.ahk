;-----------------------------
;
; Function: InfoGUI
;
; Description:
;
;   Displays a simple read-only informational window.
;
; Parameters:
;
;   p_Owner - GUI owner of the InfoGUI window. [Optional] The default is 0 (no
;       owner).  If the value is not an integer between 1 and 99, the
;       AlwaysOnTop attribute is added to the InfoGUI window to make sure that
;       the window is not lost.
;
;   p_Text - The text that is displayed in the information window.
;
;   p_Title - Window title. [Optional] The default is the current script name
;       sans the extension.
;
;   p_GUIOptions - GUI options. [Optional] See the *GUI Options* section for
;       more information.
;
;   p_ObjectType - Object type. [Optional] See the *Object Type* section for
;       more information.
;
;   p_ObjectOptions - Object options. [Optional] See the *Object Options*
;       section for more information.
;
;   p_BGColor - Sets the background color of the object. [Optional]  If
;       null/blank (the default) or not specified, the system default color for
;       a "readonly" object is used.  To set, specify one of the 16 primary HTML
;       color names or a 6-digit hex RGB color value.  For example, "White" or
;       "F0F0F0".  For more information, see the AutoHotkey documentation
;       (Keyword: color names)
;
;   p_Font - The typeface name of a font that will be used as the font for the
;       text in the object.  Ex: "Arial". [Optional] If null/blank (the default)
;       or not specified, a font with the same attributes as the message box
;       font is used.
;
;   p_FontOptions - Font options. [Optional] See the *Font Options* section
;       for more information.
;
;   p_Timeout - Window timeout (in seconds). [Optional] The default is blank
;       (no timeout).
;
; GUI Options:
;
;   The p_GUIOptions parameter allows the developer to specify characteristics
;   of the InfoGUI window.  If null/blank or not specified, the defaults are the
;   options in the s_DefaultGUIOptions variable (if any).  Some common options
;   include the following (not case sensitive):
;
;   Border - Also known as "+Border".  If used with the "-Caption" option,
;       creates a thin border around the window.
;
;   -Border - If used without the "-Caption" option, removes the title bar from
;       the window and creates a thick border around the window.
;
;   -Caption - Removes the title bar from the window.
;
;   DPIScale - [AutoHotkey v1.1.11+] Also known as "+DPIScale".  Enables the
;       DPIScale feature which is disabled by default.  Hint: Do not enable the
;       DPIScale feature when using the "wc" (width in characters) option in the
;       p_ObjectOptions parameter.
;
;   -MaximizeBox - Disables the maximize button in the title bar (if it exists).
;       This option is commonly used with the +Resize option.
;
;   -MinimizeBox - Disables the minimize button in the title bar (if it exists).
;
;   Resize - Also known as "+Resize".  Makes the window resizable and enables
;       the maximize button (if it exists).  See the "-MaximizeBox" option.
;       This option is best used with the "Edit" object type and when the text
;       is long or dynamic.
;
;   -SysMenu - This option removes the following from the title bar: System
;       Menu, Program icon, Minimize button, Maximize button, and Close button.
;
;   ToolWindow - Also known as "+ToolWindow".  Creates a narrow title bar and
;       removes the minimize and maximize buttons (if they exist).
;
;   To use more than one option, include a space between each option.  For
;   example: "+Resize -MaximizeBox".
;
;   To ensure that InfoGUI window is modal (and/or acts like it), the
;   "-MinimizeBox" option is always added to this parameter.
;
;   For more information and a complete list of GUI options, see the AutoHotkey
;   documentation Keyword: GUI, Section: Options)
;
; Font Options:
;
;   The p_FontOptions parameter is used to specify font options such as size and
;   text color.  If null/blank or not specified, the system default font options
;   are used.  Some common font options include the following (not case
;   sensitive):
;
;   bold - Set the weight of the font to 700, i.e. bold.
;
;   c{color} - Text color.  "{color}" is one of 16 supported color names (see
;       the AutoHotkey documentation for list of possible color names) or a
;       6-digit hex RGB color value.  Example values: Blue or FF00FA.
;
;   italic - Create an italic font.
;
;   s{size in points} -  Font size (in points).  For example: s12.
;
;   strike - Create a strikeout font.
;
;   underline -  Create an underlined font.
;
;   w{font weight} - Font weight (thickness or boldness), which is an integer
;       between 1 and 1000 (400 is normal and 700 is bold).  For example: w600
;
;   To use more than one option, include a space between each option.  For
;   example, "cBlue s10 bold underline".
;
;   If the p_Font parameter is blank/null _and_ a font size option (Ex: "s14")
;   is not specified in this parameter, then the font size of the message box
;   font is added to the parameter.
;
;   For more information and a complete list of font options, see the
;   AutoHotkey documentation Keyword: GUI, Section: Font).
;
; Object Type:
;
;   The p_ObjectType parameter determines how the text will be displayed and how
;   the user will interact with the object.  Valid values are "Edit" and "Text".
;
;   The "Edit" object type (the default) is selectable (the users can mark and
;   copy) and a vertical scroll bar is created so the user can scroll through
;   large amounts of text.  The "Resize" GUI option is sometimes used with this
;   object type.
;
;   The "Text" object type is not selectable and a scroll bar is not created.
;   However, the entire InfoGUI window can be moved by dragging anywhere inside
;   of the text object.  Also, a context menu and a Ctrl+C hotkey is enabled to
;   allow the user to copy the text to the clipboard.
;
; Object Options:
;
;   The p_ObjectOptions parameter allows the developer to specify
;   characteristics of the Edit or Text control.  If null/blank or not
;   specified, the options set in the s_DefaultObjectOptions variable (if any)
;   are used. Some common options include the following (not case sensitive):
;
;   Border - Also known as "+Border".  This option creates a thin-line border
;       around the object.  Depending on what other parameter values are defined
;       (or not defined), the border may give the object the illusion that it is
;       indented (sunken).  Observation: Doesn't do much on more recent
;       versions of Windows.
;
;   c{Color} - Font color.  "Color" is an HTML color name or 6-digit hex RGB
;       color value.  If this option is used, it will override the "color"
;       option of the p_FontOptions parameter (if defined).
;
;   Center - Also known as "+Center".  Centers the text within its available
;       width.
;
;   h{pixels} - Height (in pixels) of the object.  This option is *not*
;       recommended.  Use the r{NumberOfRows} option instead.
;
;   r{NumberOfRows} - Rows of text to display.
;
;   Right - Also known as "+Right".  Right-justifies the text within its
;       available width.
;
;   -VScroll - Removes the vertical scroll bar ("Edit" object type only).
;
;   w{NumberOfPixels} - Width, in pixels.  Ex: w200.
;
;   wc{NumberOfChars} - Width, in average characters of the specified or default
;       font.  Ex: wc40.
;
;   To use more than one option, include a space between each option. For
;   example, "wc60 r20 -VScroll".
;
;   If the "w" or "wc" options are not specified by the developer or by default,
;   the width of the object is determined by the width of the lines of text in
;   the p_Text parameter.
;
;   If the "h" (height) or "r" (row) options are not specified by the developer
;   or by default, the height of the object is determined by the number of lines
;   of text in the p_Text parameter.
;
;   For more information and a complete list of options, see the AutoHotkey
;   documentation (Keyword: GUI, Section: Positioning and Sizing of Controls)
;
; Returns:
;
;   TRUE if the InfoGUI window was created and closed successfully, FALSE if the
;   function was unable to create the InfoGUI window (very rare) or if a InfoGUI
;   window is already open when the function is called.  Calling this function
;   when a InfoGUI window is already open can occur if the script contains
;   multiple triggers (usually hotkeys and/or buttons) that call the InfoGUI
;   function.
;
; Calls To Other Functions:
;
; * Fnt [Library]
; * MoveChildWindow
; * WinGetPosEx
;
; Development, Processing, and Usage Notes:
;
; * This function does not return until the InfoGUI window is closed.
;
; * If a GUI number (integer between 1 and 99) is specified for the p_Owner
;   parameter, the InfoGUI window is made modal.  If a non-modal window is
;   desired, set p_Owner to the window's handle or to 0.  Programming note:
;   Ownership is only assigned if p_Owner contains a GUI number.  This
;   limitation may change in the future.
;
; * Because of the large number of possible values, many of the function
;   parameters are not checked for integrity.  Many times the invalid values are
;   simply ignored.  However, invalid values may cause the script to fail.  If
;   using AutoHotkey v1.1+, invalid parameter values may cause the script to
;   fail on startup.  Be sure to carefully select the parameter values and test
;   thoroughly on all versions of AutoHotkey that the script will be used.
;
; Customizing:
;
;   This function can be customized in an infinite number of ways.  The quickest
;   and most effective customization would be to change the default values for
;   the parameters.  Note that default values were purposely excluded from the
;   function definition so that the default values would not have to be changed
;   twice -- once in the function definition and again in the "Parameters"
;   section of the code.
;
;-------------------------------------------------------------------------------
InfoGUI(p_Owner=""
       ,p_Text=""
       ,p_Title=""
       ,p_GUIOptions=""
       ,p_ObjectType=""
       ,p_ObjectOptions=""
       ,p_BGColor=""
       ,p_Font=""
       ,p_FontOptions=""
       ,p_Timeout="")
    {
    Static s_GUI:=0
                ;-- This variable stores the currently active GUI.  If not zero
                ;   when entering the function, the GUI is currently showing.

          ,s_StartGUI:=46
                ;-- Default starting GUI window number for InfoGUI window.
                ;   Change if desired.

          ,s_DefaultGUIOptions:=""
                ;-- Default GUI options which are used if the p_GUIOptions
                ;   parameter is null/blank.  Leave blank for no defaults.

          ,s_DefaultObjectOptions:="wc81 r15"
                ;-- Default object options which are used if the p_ObjectOptions
                ;   parameter is null/blank.  Set to blank for no defaults.

    ;[===========================]
    ;[  Window already showing?  ]
    ;[===========================]
    if s_GUI
        {
        outputdebug,
           (ltrim join`s
            End Func: %A_ThisFunc% -
            A %A_ThisFunc% window already exists.
           )

        Return False
        }

    ;[==================]
    ;[    Parameters    ]
    ;[  (Set defaults)  ]
    ;[==================]
    ;-------------------------
    ;-- Font and Font options
    ;-------------------------
    ;-- These parameters are processed first because they are used by other
    ;   parameters.
    p_Font=%p_Font%                 ;-- AutoTrim
    p_FontOptions=%p_FontOptions%   ;-- AutoTrim
    if not StrLen(p_Font)
        {
        p_Font:=Fnt_GetMessageFontName()
        l_FontSizeOption:=False
        Loop Parse,p_FontOptions,%A_Space%
            {
            if (SubStr(A_LoopField,1,1)="s")
                {
                l_FontSize:=SubStr(A_LoopField,2)
                if l_FontSize is Integer
                    {
                    l_FontSizeOption:=True
                    Break
                    }
                }
            }

        ;-- If font size has not been specified, add the font size of the
        ;   Message font to the p_FontOptions parameter.
        if not l_FontSizeOption
            p_FontOptions.=(StrLen(p_FontOptions) ? A_Space:"")
                . "s" . Fnt_GetMessageFontSize()
        }

    ;---------
    ;-- Owner
    ;---------
    p_Owner=%p_Owner%  ;-- AutoTrim
    if p_Owner is not Integer
        p_Owner:=0

    ;-- Owner window exist?
    if p_Owner Between 1 and 99
        {
        gui %p_Owner%:+LastFoundExist
        IfWinNotExist
            {
            outputdebug,
               (ltrim join`s
                Function: %A_ThisFunc% -
                Owner window does not exist.  p_Owner=%p_Owner%
               )

            p_Owner:=0
            }
        }

    ;---------
    ;-- Title
    ;---------
    p_Title=%p_Title%  ;-- AutoTrim
    SplitPath A_ScriptName,,,,l_ScriptName
    if not StrLen(p_Title)
        p_Title:=l_ScriptName
     else
        {
        ;-- Append to script name if p_title begins with "++"?
        if (SubStr(p_Title,1,2)="++")
            {
            StringTrimLeft p_Title,p_Title,2
            p_Title:=l_ScriptName . A_Space . p_Title
            }
        }

    ;---------------
    ;-- GUI Options
    ;---------------
    p_GUIOptions=%p_GUIOptions%  ;-- AutoTrim
    if p_GUIOptions is Space
        p_GUIOptions:=s_DefaultGUIOptions

    p_GUIOptions:=p_GUIOptions . " -MinimizeBox"

    ;---------------
    ;-- Object Type
    ;---------------
    p_ObjectType=%p_ObjectType%  ;-- AutoTrim
    if p_ObjectType not in Edit,Text
        p_ObjectType:="Edit"

    ;-- Identify Move command and ClassNN
    l_MoveCmd:="Move"
    l_ClassNN:="Edit1"
    if (p_ObjectType="Text")
        {
        l_MoveCmd:="MoveDraw"
        l_ClassNN:="Static1"
        }

    ;------------------
    ;-- Object options
    ;------------------
    p_ObjectOptions=%p_ObjectOptions%  ;-- AutoTrim
    if p_ObjectOptions is Space
        p_ObjectOptions:=s_DefaultObjectOptions

    ;-- Extract, process, and rebuild options
    l_ObjectOptions:=""
    Loop Parse,p_ObjectOptions,%A_Space%
        {
        ;-- Blank or too short?
        if (StrLen(A_LoopField)<2)
            Continue

        ;-- Break it down
        l_Option      :=A_LoopField
        l_OptionPrefix:=""
        if (SubStr(A_LoopField,1,1)="+" or SubStr(A_LoopField,1,1)="-")
            {
            l_OptionPrefix:=SubStr(A_LoopField,1,1)
            StringTrimLeft l_Option,l_Option,1
            }

        ;-- Width in number of average characters
        if (InStr(l_Option,"wc")=1)
            {
            l_NumberOfAverageChars:=SubStr(l_Option,3)
            if l_NumberOfAverageChars is Integer
                {
                hFont:=0
                if StrLen(p_Font) or StrLen(p_FontOptions)
                    hFont:=Fnt_CreateFont(p_Font,p_FontOptions)

                l_Option:="w" . Fnt_GetFontAvgCharWidth(hFont)*l_NumberOfAverageChars
                Fnt_DeleteFont(hFont)
                }
            }

        ;-- Append the option to l_ObjectOptions
        l_ObjectOptions.=(StrLen(l_ObjectOptions) ? A_Space:"")
            . l_OptionPrefix
            . l_Option
        }

    ;-- Replace p_ObjectOptions with the rebuilt list of options
    p_ObjectOptions:=l_ObjectOptions

    ;---------
    ;-- Misc.
    ;---------
    p_BGColor=%p_BGColor%   ;-- AutoTrim

    ;-----------
    ;-- Timeout
    ;-----------
    p_Timeout=%p_Timeout%  ;-- Autotrim
    if p_Timeout is Number
        p_Timeout:=p_Timeout*1000
     else
        p_Timeout:=""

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
            MsgBox
                ,0x40010
                    ;-- 0x0 (OK button) + 0x10 (Error icon) + 0x40000 (AOT)
                ,%A_ThisFunc% Error,
                   (ltrim join`s
                    Unable to create a %A_ThisFunc% window.  GUI windows
                    %s_StartGUI% to 99 are already in use.  %A_Space%
                   )

            Return False
            }

        ;-- Increment window number
        s_GUI++
        }

    ;[================]
    ;[  Context Menu  ]
    ;[================]
    Menu InfoGUI_ContextMenu,Add        ;-- Create stub (needed for 1st call)
    Menu InfoGUI_ContextMenu,DeleteAll  ;-- Clear menu

    ;-- Context menu items
    Menu InfoGUI_ContextMenu,Add,&Copy All`tCtrl+C, InfoGUI_CopyToClipboard
    Menu InfoGUI_ContextMenu,Add
    Menu InfoGUI_ContextMenu,Add,Close`tAlt+F4,     InfoGUI_Close

    ;[=============]
    ;[  Build GUI  ]
    ;[=============]
    ;-- Owner?
    if p_Owner Between 1 and 99
        {
        ;-- Disable Owner, give ownership of GUI to Owner
        gui %p_Owner%:+Disabled      ;-- Disable Owner window
        gui %s_GUI%:+Owner%p_Owner%  ;-- Set ownership
        }
     else
        gui %s_GUI%:+Owner           ;-- Give ownership to the script window

    ;-- GUI Options
    gui %s_GUI%:Margin,0,0
    gui %s_GUI%:-DPIScale
        ;-- Disable AutoHotkey v1.1.11+ feature that is enabled by default
    gui %s_GUI%:+LabelInfoGUI_ %p_GUIOptions%
    if p_Owner not Between 1 and 99
        gui %s_GUI%:+AlwaysOnTop

    ;-- Set background color
    if p_BGColor is not Space
        gui %s_GUI%:Color,%p_BGColor%

    ;-- Set font and font options
    gui %s_GUI%:Font,%p_FontOptions%,%p_Font%

    ;-- Create object (Text or Edit)
    Static InfoGUI_Object
    gui %s_GUI%:Add
       ,%p_ObjectType%
       ,% ""
            . p_ObjectOptions . A_Space
            . "+ReadOnly "
            . "vInfoGUI_Object "
            . "gInfoGUI_Move "
       ,%p_Text%
        ;-- Note: The object is populated here just in case the contents are
        ;   needed to determine the width and/or height of the control.

    ;-- Reset font to system default
    gui %s_GUI%:Font

    ;-- Clear object
    GUIControl %s_GUI%:,InfoGUI_Object,%A_Space%
        ;-- Note: Object is cleared here so that the user will not experience a
        ;   Screen flicker ("Edit" object type only) when the window is shown.

    ;-- Collect window handle
    gui %s_GUI%:+LastFound
    WinGet hInfoGUI,ID
    GroupAdd InfoGUI_Group,ahk_id %hInfoGUI%

    ;-- Show it
    if p_Owner
        {
        ;-- Render but don't show
        gui %s_GUI%:Show,Hide,%p_Title%

        ;-- Move (center) and show window
        MoveChildWindow(p_Owner,hInfoGUI,"Show")
        }
     else
        gui %s_GUI%:Show,,%p_Title%

    ;-- Populate object
    GUIControl %s_GUI%:,InfoGUI_Object,%p_Text%
        ;-- Note: Object is (re)populated after the window is displayed so that
        ;   the contents are not selected.

    ;[====================]
    ;[  Timer and Hotkey  ]
    ;[====================]
    if p_Timeout
        SetTimer InfoGUI_Timer,%p_Timeout%

    if (p_ObjectType="Text")
        {
        Hotkey IfWinActive,ahk_group InfoGUI_Group
        Hotkey ^c,InfoGUI_CopyToClipboard,On
        Hotkey IfWinActive
        }

    ;[=====================]
    ;[  Wait until window  ]
    ;[      is closed      ]
    ;[=====================]
    WinWaitClose ahk_id %hInfoGUI%
    Return True  ;-- End of function


    ;*****************************
    ;*                           *
    ;*                           *
    ;*        Subroutines        *
    ;*         (InfoGUI)         *
    ;*                           *
    ;*                           *
    ;*****************************
    ;***************************
    ;*                         *
    ;*    Copy to Clipboard    *
    ;*                         *
    ;***************************
    InfoGUI_CopyToClipboard:

    ;-- Add CR if/where needed
    l_Text:=p_Text
    if l_Text not Contains `r`n
        StringReplace l_Text,l_Text,`n,`r`n,All

    ;-- Add final CR+LF if needed
    if (SubStr(l_Text,0)<>"`n")
        l_Text.="`r`n"

    ;-- Paste to clipboard
    Clipboard:=l_Text

    ;-- Tooltip
    ToolTip All text copied to the clipboard.,25,40
    SetTimer InfoGUI_HideToolTip,4000
    return



    ;**********************
    ;*                    *
    ;*    Context menu    *
    ;*                    *
    ;**********************
    InfoGUI_ContextMenu:

    ;-- Show menu.  Note: This menu will only show if object type is "Text"
    Menu InfoGUI_ContextMenu,Show,%A_GUIX%,%A_GUIY%
    return

    
    ;**********************
    ;*                    *
    ;*    Hide Tooltip    *
    ;*                    *
    ;**********************
    InfoGUI_HideToolTip:
    SetTimer %A_ThisLabel%,Off
    ToolTip
    return


    ;**************
    ;*            *
    ;*    Move    *
    ;*            *
    ;**************
    InfoGUI_Move:
    PostMessage 0xA1,2  ;-- SKAN trick.  Only works if object type is "Text"
    return


    ;****************
    ;*              *
    ;*    Resize    *
    ;*              *
    ;****************
    InfoGUI_Size:
    if (A_EventInfo=1)  ;-- Minimize
        return

    ;-- Move it
    GUIControl
        ,%s_GUI%:%l_MoveCmd%
        ,%l_ClassNN%
        ,% "w" . A_GUIWidth . " h" . A_GUIHeight


    return


    ;***********************
    ;*                     *
    ;*    Close up shop    *
    ;*                     *
    ;***********************
    InfoGUI_Timer:
    InfoGUI_Escape:
    InfoGUI_Close:

    ;-- Turn off timer
    SetTimer InfoGUI_Timer,Off

    ;-- Hide Tooltip
    gosub InfoGUI_HideToolTip

    ;-- Disable hotkey
    if (p_ObjectType="Text")
        {
        Hotkey IfWinActive,ahk_group InfoGUI_Group
        Hotkey ^c,InfoGUI_CopyToClipboard,Off
        Hotkey IfWinActive
        }

    ;-- Enable Owner window
    if p_Owner Between 1 and 99
        gui %p_Owner%:-Disabled

    ;-- Destroy the InfoGUI window so that it can be be reused
    gui %s_GUI%:Destroy
    s_GUI:=0
    return  ;-- End of subroutines
    }
