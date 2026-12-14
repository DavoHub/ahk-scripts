/*
;------------------------------

  Function: LVM_ItemManagerGUI v0.1 (Preview)
 
  Description:
 
    Creates a simple dialog to allow the user to add, insert, copy, or modify an
    item, or specific columns of an item.  See the *Remarks* section for more
    information.
 
  Parameters:
 
    p_Owner - The GUI owner of the LVM_ItemManagerGUI window. [Optional] The
        default is 0 (no owner).  If a valid GUI number is not specified, the
        AlwaysOnTop attribute is added to make sure that the window is not lost.
 
    hLV - Handle to ListView control.

    p_Item - Zero-based item index.

    p_Column - Column index or comma-delimited list of column indexes to manage.
        [Optional] In addition, the following values can be used:
 
        (start code)
        Value(s)
        --------
                Description/Comment
                -------------------
 
        -1
 
                All columns in column index order, i.e., the original order the
                columns were arranged. [Default]
 
        -2
 
                All columns in the current order they are arranged.
 
        -3
        Select
        Selected
 
                The selected column only (Windows XP+).
 
        -4
 
                Only columns that are showing, i.e., the column width is greater
                than zero.  Text is collected from columns in the column index
                order, i.e., the original order the columns were arranged.
 
        -5

                Only columns that are showing, i.e., the column width is greater
                than zero.  Text is collected from columns in the current order
                they are arranged.
        (end)

    p_Mode - Mode.  The default is "Edit".  This parameter determines how the
        LVM_ItemManagerGUI window will be used.  The following values are
        supported:

        (start code)
                Mode Options
        Mode    (Optional)      Description
        ----    ------------    -----------
        Add                     Add an item to the end of the list.

        Copy    Before          Using the specified item as a template, create a
                                new item after the specified item (the default)
                                or before the specified item if the "Before"
                                mode option is specified.

        Edit    Apply           Edit the specified item.  
                UpDown          
                Track           The "Apply" option adds an "Apply" button to the
                                the window.  This button allows the user to make
                                incremental changes to the item that is being
                                edited.

                                The "UpDown" option adds "Up" and "Down" buttons
                                to the window that allow the user to navigate up
                                and down (by item index) through the contents of
                                the ListView control.

                                The "Track" option is used in conjunction with
                                the "UpDown" option.  See the *Remarks* section
                                for a complete description.

        Insert  After           Insert a new item before the specified item
                                (the default) or after the specified item if
                                the "After" mode option is specified.

        View    UpDown          View the specified item.
                Track           
                                The "UpDown" option adds "Up" and "Down" buttons
                                to the window that allow the user to navigate up
                                and down (by item index) through the contents of
                                the ListView control.

                                The "Track" option is used in conjunction with
                                the "UpDown" option.  See the *Remarks* section
                                for a complete description.

        If one or more mode options are specified, they must be delimited by a
        space.  Ex: "Insert After".  Important: Extraneous mode options are
        not allowed.  If a mode only allows for one mode option, multiple mode
        options may cause the all mode options to be ignored.
        (end)

    p_EditOptions - Options for the Edit control(s). [Optional] The default
        is blank/null.  See the *Edit Options* for more information.
 
    p_Handler - Name of a developer-defined function used to evaluate and/or
        process the text when the "Add", "Insert", or "Save" button is pressed.
        If defined, this function is called once for every column specified in
        the p_Column parameter.  See the *Handler* section for all of the
        details.

    p_Title - Title for the LVM_ItemManagerGUI window. [Optional] If blank
        (the default), the script uses the value of p_Mode to automatically
        generate a title.

    p_Position - Position where the LVM_ItemManagerGUI window is displayed
        relative to the owner window.  The default is "Center".  This parameter
        is used by the *MoveChildWindow* function.

  Edit Options:

    The p_EditOptions parameter allow the developer to override the default
    characteristics of the edit control fields that contain the text for each of
    the columns.  Some common options include the following (not case
    sensitive):

    c{Color} -  Font color.  "{Color}" is an HTML color name or 6-digit hex RGB
        color value.  Example values: Blue, F0F0F0, EEAA99.   For more
        information, see the AutoHotkey documentation (Keyword: color names)

    Center - Centers the control's text within its available width.

    h{pixels} -  The height (in pixels) of the control.  This option is NOT
        recommended.  If neede, use the r (Row) option instead.

    Limit - Restricts the user's input to the visible width of the edit field.
        Alternatively, to limit input to a specific number of characters,
        include a number immediately afterward.  For example, Limit10 would
        allow no more than 10 characters to be entered.

    Lowercase -  The text displayed by the function and typed by the user is
        automatically converted to lowercase.

    Number - Prevents the user from typing anything other than digits into the
        field.  However, in older versions of Windows it is still possible to
        paste non-digits into the field.

    r{NumberOfRows} -  Rows of text.  For example: r9.  This option is usually
        preferable to the h (Height) option because it will automatically adjust
        to a specified or system font size whereas the h (Height) option will
        always render to the specified height.  If both the r (Rows) and h
        (Height) options are specified, the h (height) option will take
        precedence. Hint: To force the function to only use single-line edit
        controls, use "r1".

    Right - Right-justifies the control's text within its available width.

    Uppercase - The text displayed by the function and typed by the user is
        automatically converted to uppercase.

    w{NumberOfPixels} - Width, in pixels.  Ex: w200.

    wc{NumberOfChars} - Width, in average characters of the default GUI font.
        Ex: wc40.

    WantReturn - Also known as +WantReturn.  Allows the Return button to be used
        in a multiline Edit control so that the text can be broken into multiple
        lines.  The text in a ListView control does not typically include
        multiple lines of text and so the "-WantReturn" option is included by
        default. To override this default, include this option.

    To use more than one option, include a space between each option.  For
    example: w100 r1 cBlue Number.  For more information, see the AutoHotkey
    documentation (Keyword: GUI Control Types, Section: Edit)

    Important: If not specified correctly, these options may cause the
    script to fail.  For AutoHotkey v1.1+, invalid options may cause the
    script to fail on startup.  Be sure to fully test each option.

  Returns:

  * -1 is returned if there was an error before the LVM_ItemManagerGUI window
    was displayed.  For these type of errors, a developer-friendly message
    describing the error is dumped to the debugger.  Use a debugger or debug
    viewer to see the messages.

  * If a new item was created, the index of the new item is returned.  This
    occurs when the user presses the "Add" or "Insert" button.

  * If an item was modified (at least once), the index of the modified item is
    returned.  This occurs when the user presses the "Apply" and/or "Save"
    button.

    If more than one item was modified (possible with "Edit" mode and if the
    "UpDown" mode option is specified), a comma-delimited list of the item
    indexes that were updated is returned.  If an item was modified more than
    once, only the first update of the item is include in the list.  Note: The
    list of item indexes will be in the order the items were updated (sans
    duplidate updates).  To arrange the list in item index order, simply sort
    the return value.

  * -2 is returned if the user closes the LVM_ItemManagerGUI without making or
    saving any changes at any time.  Under most circumstances, this usually
    means that the user clicked on the "Cancel" or "Close" button or pressed the
    Escape key.
    
  Calls To Other Functions:
 
  * <LVM_CleanDL>
  * <LVM_GetAllColumns>
  * <LVM_GetColumnCount>
  * <LVM_GetColumnOrder>
  * <LVM_GetColumnTitle>
  * <LVM_GetColumnWidth>
  * <LVM_GetItemText>
  * <LVM_GetSelectedColumn>
  * <LVM_GetStringWidth>
  * <LVM_InsertItem>
  * <LVM_SetItemText>
  * Fnt [Library]
  * MoveChildWindow
  * WinGetPosEx
 
  Remarks:

  * This function is designed to create and/or update the text of a ListView
    control.  All other ListView attributes are ignored.  When creating new
    items ("Add, "Copy", and "Insert" mode), the function returns the index of
    the item that was created.  If needed, use this value to update any other
    ListView attributes immediately after the function returns.

  * The function will attempt to display all of the columns specified by the
    p_Column parameter.  The maximum number of columns that can be displayed is
    limited by the 1) screen size, the 2) system font size, and 3) the amount of
    data in the columns.  By default, each edit field is allocated enough space
    to display/edit ~70 average characters of the default GUI font.  By default,
    the space for an individual column is automatically increased vertically
    (i.e. additional lines are added to the associated edit control) when
    editing or displaying existing data ("Copy", "Edit", or "View" modes).  The
    maximum number of columns that can be displayed is decreased by one for
    every extra line of data that is displayed.  Unfortunately, if there are
    more columns that there is space to display them, the OS will automatically
    truncate the information that does not fit.

  * Options specified in the p_EditOptions parameter can override the calculated
    width and height of each Edit control. The "w" (width) option will override
    the width and the "h" (height) or "r" (rows) options will override the
    height.

  * Hotkeys.  Keyboard shortcuts have been created to help navigate through
    the contents of the ListView control when using the "Edit" or "View" mode
    and the "UpDown" mode option.  They are as following:

        (start code)
        Keyboard shortcut   Description
        -----------------   -----------
        Alt+Up              Go up one item.

        Ctrl+Alt+Up         Go to the top (first) item.

        Alt+Down            Go down one item.

        Ctrl+Alt+Down       Go to the bottom (last) item.

        Ctrl+S              Save without closing the dialog.  This shortcut is
                            only available in the "Edit" mode.

                            Note: Although functionally equivalent to the
                            "Apply" button, the "Apply" mode option does not
                            have to be specified in order to use this shortcut.
        (end)

    Note: At this writing, there is no help or documentation available to the
    user to indicate that these keyboard shortcuts are available.  In the
    furture, tooltips may be added to the "Up" and "Down" buttons.

  * The "Track" mode option establishes a visual link between the information
    displayed in the LVM_ItemManagerGUI window and the related item on the
    ListView control.  When the "Up" or "Down" buttons are pressed, the related
    item on the ListView control is selected, given focus, and if needed,
    scrolled to make visible. The "Track" mode option is available for the
    "Edit" and "View" modes and is used in conjunction with the "UpDown" mode
    option.

    Use of this feature can destroy the integrity of the user's original
    selection, i.e. the ListView control isn't where it was before calling the
    function.  If desired/required, selection and location integrity can be
    reestablished by selecting, setting focus, and ensuring visibility of the
    original item after calling this function.

  * The code in this AutoHotkey library file include context-senstive hotkeys
    that can be interpreted as subroutines.  Insert/Include this library file
    _after_ the auto-execution section of a script.

  Handler:

    The "Handler" is an optional developer-created function used to process the
    contents (text) of a ListView item when creating or editing an item.  If the
    name of a handler function is specified in the p_Handler parameter, it is
    called once for every column specified in the p_Column parameter.
 
    The handler must have 7 parameters.  Additional parameters are allowed but
    must be optional (defined with a default value).  The parameters are
    defined/used as follows (and in the following order):

        (start code)
        hDialog - The handle to the LVM_ItemManagerGUI window.

        RequestID - A unique ID (per computer session) for every item request.
            For example, if an item has 5 columns, the function will call the
            handler 5 times.  The Request ID for all 5 calls will be the same.
            This value can be used to determine if the handler is still working
            on the same item.

        Mode - The current mode.  Possible values include "Add", "Copy", "Edit",
            and "Insert".  Note: The "View" mode does not trigger the Handler
            function.
            
        hLV - The handle to the ListView control.

        Item - The zero-based item index.  For the "Edit" mode, this parameter
            contains the item that is being edited.  For the "Copy" and
            "Insert" mode, this parameter contains the item where the new
            record will be inserted before or after.  For the "Add" mode, this
            parameter should be ignored because it can contain any value.

        Column - The zero-based column index that is currently being processed.

        hEdit - The handle to the Edit control that contains the text for the
            item/column.
        (end)

    The handler is responsible for 1) getting the text from the Edit control, 2)
    determining if there is an error, 3) updating the Edit control (if needed),
    4) error processing, and 5) returning the correct flag to the calling
    program.  These topics (prefixed with the associated number) are discussed
    in the following paragraphs.

    1) Get text.  The handler is responsible for getting text from the Edit
    control that either contains the text that the user entered/updated and/or
    contains text that was collected directly from the ListView control.  Use
    the *ControlGetText* command or *Edit_GetText* function from the Edit
    library.  For example:

        (start code)
        ControlGetText Text,,ahk_id %hEdit%
        (end)

    2) Evaluate.  Determining whether the value of field is valid or not is left
    to the discretion of the developer.  Sometimes it is something simple like
    checking to see if the field is blank or if it contains a number.  Other
    times, the tests can be complex.

    3) Set text.  In addition to (or instead of) showing an error message,
    sometimes the text can be cleaned up and/or modified in some way.  In order
    for the changes to be seen and/or updated on the ListView control, the Edit
    control must be updated to reflect the change.  For speed and efficiency,
    the LVM_ItemManagerGUI function uses the modification flag on the Edit
    control to determine if the Edit control has been modified. If/When updating
    the Edit control, the modification flag on the Edit control must also be
    set.

    Using the AutoHotkey *ControlSetText* command is problematic because A) a
    delay is added every time the command is called and B) the modification flag
    on the Edit control is cleared.  The *ControlSetText* command can be used
    but it requires an extra step:

        (start code)
        EM_SETMODIFY:=0xB9
        ControlSetText,,%Text%,ahk_id %hEdit%
        SendMessage EM_SETMODIFY,True,0,,ahk_id %hEdit%
        (end)

    To avoid the delay that is added every time the *ControlSetText* command is
    called, send the *WM_SETTEXT* message directly.  For example:

        (start code)
        EM_SETMODIFY:=0xB9
        WM_SETTEXT  :=0xC
        SendMessage WM_SETTEXT,0,&Text,,ahk_id %hEdit%
        SendMessage EM_SETMODIFY,True,0,,ahk_id %hEdit%
        (end)

    If using the Edit library, just call the *Edit_SetText* function and set the
    p_SetModify parameter to TRUE.  For example:

        (start code)
        Edit_SetText(hEdit,Text,True)
        (end)

    The LVM_ItemManagerGUI function can be forced to update the ListView control
    for the current column without updating (or reading from) the Edit control
    by just setting the modification flag. For example:

        (start code)
        EM_SETMODIFY:=0xB9
        SendMessage EM_SETMODIFY,True,0,,ahk_id %hEdit%
        (end)
 
    This can be useful, for example, if the the Edit control is using an option
    that automatically converts the data when loaded (Ex: "Uppercase" and
    "Lowercase").

    4.1) Error processing, Part 1.  When an error has been identified, the
    handler can perform additional commands to assist the user before returning
    control to the calling program.  Unlike most of the other steps in this
    list, the following commands are entirely optional.

    To move the cursor to the offending field, set focus on the Edit control
    where the problem occurred.  This can be performed by using <LVM_SetFocus>
    or the *Edit_SetFocus* function if using the Edit library.  This can also be
    performed by using the *ControlFocus* command.  For example:

        (start code)
        ControlFocus,,ahk_id %hEdit%
        (end)

    Note: Focus is not automatically set by the parent function when an error
    occurs because the handler identifies when an error has been identified
    which is not necessarily on the same Edit control where the error occurred.
    It is up to the handler to determine where to set focus when an error has
    been identified.

    When an error occurs on an Edit control, it is common practice to select all
    of the text on the field so that the user can immediately replace the
    contents of the field with new text.  To select all text, use the
    *Edit_SetSel* function if using the Edit library or send the EM_SETSEL
    message directly.  For example:

        (start code)
        Static EM_SETSEL:=0x0B1
        SendMessage EM_SETSEL,0,-1,,ahk_id %hEdit%  ;-- Select all
        (end)

    4.2) Error processing, Part 2.  If an error has been found, the handler
    should display a message (MsgBox) or play a sound (SoundPlay).  Without an
    error message or sound, the user will have no indication that an error has
    occured.

    5) Return value.  If an error has been found, the handler should return
    TRUE.  The LVM_ItemManagerGUI function will immediately stop processing the
    current item.  If no errors have been found, the handler should return
    FALSE.  The LVM_ItemManagerGUI function will continue processing the item.

    A few notes:

     *  If constructed incorrectly, the handler function may cause the script to
        fail.  Be sure to test thoroughly.

     *  Carefully choose the return value.  If used incorrectly, the function
        can go into a "nothing is ever updated" loop.  Test all conditions
        thoroughly.

     *  If showing standard dialogs (MsgBox, InputBox, FileSelectFile, etc.),
        the dialogs are automatically owned by LVM_ItemManagerGUI window.
*/ 
;-------------------------------------------------------------------------------
LVM_ItemManagerGUI(p_Owner
    ,hLV
    ,p_Item
    ,p_Column=-1
    ,p_Mode="Edit"
    ,p_EditOptions=""
    ,p_Handler=""
    ,p_Title=""
    ,p_GBTitle=""
    ,p_Position="Center")
    {
    Global LVM_IMGUI_Command

    Static Dummy9042
          ,MAXINT:=0x7FFFFFFF
          ,s_GUI

           ;-- Constants
          ,s_StartGUI:=65

          ;-- Buttons
          ,s_SaveButtonClassNN  :="Button2"
          ,s_CancelButtonClassNN:="Button3"
          ,s_ApplyButtonClassNN :="Button4"
          ,s_UpButtonClassNN    :="Button5"
          ,s_DownButtonClassNN  :="Button6"

          ;-- State flags
          ,LVIS_SELECTED:=0x2

          ;-- Styles
          ,LVS_SINGLESEL:=0x4

          ;-- Messages
          ,EM_GETMODIFY:=0xB8
          ,EM_SETMODIFY:=0xB9
          ,WM_SETTEXT    :=0xC

    ;[=================]
    ;[  Already open?  ]
    ;[=================]
    if s_GUI
        {
        outputdebug,
           (ltrim join`s
            Function: %A_ThisFunc% -
            The %A_ThisFunc% window is already open
           )

        Return -1
        }

    ;[==============]
    ;[  Initialize  ]
    ;[==============]
    l_ColumnCount:=LVM_GetColumnCount(hLV)

    ;-- Flags
    l_EditModify :=False
        ;-- This flag is set to TRUE if the user makes any change to any of the
        ;   fields.

    l_EnableButtons:=True
        ;-- This flag is set to FALSE when re-enabling the buttons is not
        ;   desired.

    l_SaveError:=False
        ;-- This flag is set to TRUE is an error was discovered during the Save
        ;   process.  This flag keeps the form on the same item when the "Up" or
        ;   "Down" button is pressed.

    l_Return:=""
        ;-- This variable contains the value(s) returned by the function.  See
        ;   the *Returns* section of the documentation for more information.
    
    ;[==================]
    ;[    Parameters    ]
    ;[  (Set defaults)  ]
    ;[==================]
    ;-----------
    ;-- p_Owner
    ;-----------
    p_Owner=%p_Owner%  ;-- AutoTrim
    if p_Owner is not Integer
        p_Owner:=0
     else
        if p_Owner not Between 1 and 99
            p_Owner:=0

    ;--------
    ;-- hLV
    ;--------
    IfWinNotExist ahk_id %hLV%
        {
        outputdebug,
           (ltrim join`s
            Function: %A_ThisFunc% - Unable to find the ListView control
            specified by the hLV parameter
           )
        
        Return -1
        }

    ;------------
    ;-- p_Item
    ;------------
    l_Item=%p_Item%  ;-- Assign and AutoTrim

    ;------------
    ;-- p_Column
    ;------------
    ;-- Clean it up
    p_Column:=LVM_CleanDL(p_Column)

    ;-- All columns, original order
    if (p_Column=-1)
        p_Column:=LVM_GetAllColumns(hLV)

    ;-- All columns, current order
    if (p_Column=-2)
        p_Column:=LVM_GetColumnOrder(hLV)

    ;-- Selected column?
    if (p_Column=-3 or InStr(p_Column,"Select")=1)
        {
        p_Column:=LVM_GetSelectedColumn(hLV)

        ;-- Bounce if a column is not selected or if selected column is out of
        ;   range.
        l_MaxColumn:=l_ColumnCount-1
        if p_Column not Between 0 and %l_MaxColumn%
            {
            outputdebug,
               (ltrim join`s
                Function: %A_ThisFunc% - No selected column or selected column
                is invalid
               )

            Return -1
            }
        }

    ;-- Only columns that are showing (original column order)
    if (p_Column=-4)
        {
        p_Column:=""
        Loop %l_ColumnCount%
            if LVM_GetColumnWidth(hLV,A_Index-1)
                p_Column.=(StrLen(p_Column) ? ",":"") . A_Index-1
        }

    ;-- Only columns that are showing (current column order)
    if (p_Column=-5)
        {
        p_Column:=""
        t_Column:=LVM_GetColumnOrder(hLV)
        Loop Parse,t_Column,`,
            if LVM_GetColumnWidth(hLV,A_LoopField)
                p_Column.=(StrLen(p_Column) ? ",":"") . A_LoopField
        }

    ;-- Bounce if empty (nothing specified, selected, showing or no columns)
    if p_Column is Space
        {
        outputdebug,
           (ltrim join`s
            Function: %A_ThisFunc% - The column specified in the p_Column
            parameter is invalid or the value specified resulted in no columns
            selected
           )

        Return -1
        }

    ;----------
    ;-- p_Mode
    ;----------
    p_Mode=%p_Mode%              ;-- AutoTrim
    StringUpper,p_Mode,p_Mode,T  ;-- Just in case StringCaseSense is On

    ;-- Remove extraneous spaces
    Loop
        {
        StringReplace p_Mode,p_Mode,%A_Space%%A_Space%,%A_Space%,UseErrorLevel
        if not ErrorLevel
            Break
        }

    ;-- Extract mode and mode option
    l_Mode       :=""
    l_ModeOptions:=""
    Loop Parse,p_Mode,%A_Space%,%A_Space%
        if (A_Index=1)
            l_Mode:=A_LoopField
         else
            l_ModeOptions.=(StrLen(l_ModeOptions) ? A_Space:"") . A_LoopField

    ;-- Bounce if invalid
    if l_Mode not in Add,Copy,Edit,Insert,View
        {
        outputdebug Function: %A_ThisFunc% - Invalid mode specifed
        Return -1
        }

    ;----------------
    ;-- Edit options
    ;----------------
    p_EditOptions=%p_EditOptions%  ;-- AutoTrim
    outputdebug Before:  p_EditOptions=%p_EditOptions%

    ;-- Establish the default width
    l_EditW:=Fnt_GetFontAvgCharWidth(0)*72
    l_EditOptions:="w" l_EditW

    ;-- Extract, process, and rebuild options
    o_WantReturn:=False
    Loop Parse,p_EditOptions,%A_Space%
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

        outputdebug l_Option=%l_Option%, l_OptionPrefix=%l_OptionPrefix%

        ;-- WantReturn
        if (InStr(l_Option,"WantReturn")=1)
            o_WantReturn:=True

        ;-- Width, in pixels
        if (InStr(l_Option,"w")=1)
            {
            l_NumberOfPixels:=SubStr(l_Option,2)
            if l_NumberOfPixels is Integer
                l_EditW:=l_NumberOfPixels
            }

        ;-- Width, in average characters
        if (InStr(l_Option,"wc")=1)
            {
            l_NumberOfAverageChars:=SubStr(l_Option,3)
            if l_NumberOfAverageChars is Integer
                {
                ;-- Set l_EditW and update l_Option
                l_EditW:=Fnt_GetFontAvgCharWidth()*l_NumberOfAverageChars
                l_Option:="w" . l_EditW
                }
            }

        ;-- Append the option to l_EditOptions
        l_EditOptions.=(StrLen(l_EditOptions) ? A_Space:"")
            . l_OptionPrefix
            . l_Option
        }

    ;-- If a "WantReturn" option was not specified, append to force -WantReturn
    if not o_WantReturn
        l_EditOptions.=" -WantReturn"

    ;-- Replace p_EditOptions with the rebuilt list of options
    p_EditOptions:=l_EditOptions
    outputdebug After:  p_EditOptions=%p_EditOptions%

    ;-----------
    ;-- p_Title
    ;-----------
    p_Title=%p_Title%  ;-- AutoTrim
    if not StrLen(p_Title)
        p_Title:=l_Mode . " Item"
     else
        {
        ;-- Append to the script name if p_title begins with "++"?
        if (SubStr(p_Title,1,2)="++")
            {
            StringTrimLeft p_Title,p_Title,2
            SplitPath A_ScriptName,,,,l_ScriptName
            p_Title:=l_ScriptName . A_Space . p_Title
            }
        }

    ;-------------
    ;-- p_GBTitle
    ;-------------
    p_GBTitle=%p_GBTitle%  ;-- AutoTrim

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
                Function: %A_ThisFunc% Error -
                Unable to create %A_ThisFunc% window.  GUI windows %s_StartGUI%
                to 99 are already in use.
               )

            Return -1
            }

        ;-- Increment window
        s_GUI++
        }

;;;;;    ;[========]
;;;;;    ;[  Menu  ]
;;;;;    ;[========]
;;;;;    ;-- File menu
;;;;;    Menu LVM_IMGUI_FileMenu,Add         ;-- Stub (needed for the 1st call)
;;;;;    Menu LVM_IMGUI_FileMenu,DeleteAll   ;-- Clear menu
;;;;;
;;;;;    Menu LVM_IMGUI_FileMenu,Add,&Close`tAlt+F4,LVM_IMGUI_Close
;;;;;
;;;;;    ;-- Menu bar
;;;;;    Menu LVM_IMGUI_MenuBar,Add,&File,  :LVM_IMGUI_FileMenu

    ;[=============]
    ;[  Build GUI  ]
    ;[=============]
    ;-- Set ownership
    if p_Owner
        {
        gui %p_Owner%:+Disabled      ;-- Disable Owner window
        gui %s_GUI%:+Owner%p_Owner%  ;-- Give ownership of GUI to Owner
        }
     else
        gui %s_GUI%:+Owner           ;-- Give ownership to the script window

    ;-- Collect window handle
    gui %s_GUI%:+LastFound
    WinGet hLVM_IMGUI,ID
    GroupAdd LVM_IMGUI_Group,ahk_id %hLVM_IMGUI%

    ;---------------
    ;-- GUI options
    ;---------------
    Fnt_GetDefaultGUIMargins(0,l_MarginX,l_MarginY)
    l_MarginX:=l_MarginY

    gui %s_GUI%:Margin,%l_MarginX%,%l_MarginX%
    gui %s_GUI%:-DPIScale
        ;-- Disable AutoHotkey v1.1.11+ feature that is enabled by default
    gui %s_GUI%:+LabelLVM_IMGUI_ -MinimizeBox -MaximizeBox
    if not p_Owner
        gui %s_GUI%:+AlwaysOnTop

    ;---------------
    ;-- GUI objects
    ;---------------
    ;-- Determine prompt width
    l_PromptW:=0
    Loop Parse,p_Column,`,
        {
;;;;;        l_ColumnW:=LVM_GetStringWidth(hDummyLV,LVM_GetColumnTitle(hLV,A_LoopField))+8
        l_ColumnW:=Fnt_GetStringWidth(0,LVM_GetColumnTitle(hLV,A_LoopField))+8
        if (l_ColumnW>l_PromptW)
            l_PromptW:=l_ColumnW
        }

    outputdebug l_PromptW=%l_PromptW%

    ;-- Truncate if too long
    if (l_PromptW>l_EditW)
        l_PromptW:=l_EditW

    ;-- Group Box
    Static LVM_IMGUI_GroupBox
    gui %s_GUI%:Add                                                 ;-- Button1
       ,GroupBox
       ,xm w100 h100 vLVM_IMGUI_GroupBox  ;-- Final size adjusted later
       ,%p_GBTitle%

    ;-- Prompts and associated edit fields
    l_EditCount:=0
    Loop Parse,p_Column,`,
        {
        ;-- Count it
        l_EditCount++

        ;-- Add Prompt
        gui %s_GUI%:Add
           ,Text
           ,% (A_Index=1 ? "xp+" . l_MarginX . A_Space:"xs ")
                    ;-- x
                . (A_Index=1 ? "yp+" . Round(l_MarginY*2.6) . A_Space:"y+0 ")
                    ;-- y
                . (A_Index=1 ? "Section ":"")
                . "w" . l_PromptW . A_Space             ;-- Width
                . "r1 "                                 ;-- # of rows
           ,% LVM_GetColumnTitle(hLV,A_LoopField) . ":"

        ;-- Collect text
        l_Text:=""
        if l_Mode not in Add,Insert
            {
            l_Text:=LVM_GetItemText(hLV,l_Item,A_LoopField)

            ;-- If appropriate, prepend "Copy of "
            if (l_Mode="Copy" and A_Index=1)
                l_Text:="Copy of " . l_Text
            }

        ;-- Add Edit control
        gui %s_GUI%:Add
           ,Edit
           ,% (Instr(p_Column,",") ? "x+0 ":"xs y+1 ")  ;-- x/y
                . ((l_Mode="View") ? "+ReadOnly ":"")   ;-- Read only
                . p_EditOptions . A_Space               ;-- Default and/or developer-specified options
                . "hWndhEdit" . A_Index . A_Space
                . "gLVM_IMGUI_EditAction "
           ,%l_Text%

        ;-- Set the modify flag on the edit control?
        ;   Note: The function's l_EditModify flag is not set here.  This allows
        ;   the user to Escape or close the window without making any changes
        ;   and not be prompted to save the changes.
        if (l_Mode="Copy")
            if StrLen(l_Text)
                SendMessage EM_SETMODIFY,True,0,,% "ahk_id " . hEdit%A_Index%
        }

    ;-- Resize the group box
    GUIControlGet $Group1Pos,%s_GUI%:Pos,LVM_IMGUI_GroupBox
    GUIControlGet $Group2Pos,%s_GUI%:Pos,Edit%l_EditCount%
    GUIControl
        ,%s_GUI%:Move
        ,LVM_IMGUI_GroupBox
        ,% "w" . ($Group2PosX-$Group1PosX+$Group2Posw)+l_MarginX . A_Space
        .  "h" . ($Group2PosY-$Group1PosY)+$Group2PosH+l_MarginY

    ;-- Recollect the position of the group box
    GUIControlGet LVM_IMGUI_GBPos,%s_GUI%:Pos,LVM_IMGUI_GroupBox

    ;-----------
    ;-- Buttons
    ;-----------
    ;-- Save
    Static LVM_IMGUI_Save
    gui %s_GUI%:Add                                                 ;-- Button2
       ,Button
       ,% "xm y" . LVM_IMGUI_GBPosY+LVM_IMGUI_GBPosH+l_MarginY . A_Space
            . "vLVM_IMGUI_Save "
            . "gLVM_IMGUI_SaveAndExit "
       ,%A_Space%     &Save     %A_Space%     ;-- Default value

    ;-- Update prompt and/or attributes
    if (l_Mode="Add")
        GUIControl,%s_GUI%:,LVM_IMGUI_Save,&Add
     else if (l_Mode="Copy")
        GUIControl %s_GUI%:Enable,LVM_IMGUI_Save
     else if (l_Mode="Insert")
        GUIControl,%s_GUI%:,LVM_IMGUI_Save,&Insert
     else if (l_Mode="View")
        {
        GUIControl,%s_GUI%:,LVM_IMGUI_Save,&OK
;;;;;        GUIControl %s_GUI%:Enable,LVM_IMGUI_Save
        }

    ;-- Cancel
    gui %s_GUI%:Add                                                 ;-- Button3
       ,Button
       ,% ""
            . "x+" . l_MarginX . A_Space
            . "wp hp "
            . ((l_Mode="View") ? "+Disabled ":"")
            . "gLVM_IMGUI_Cancel "
       ,Cancel

    ;-- Apply
    if (l_Mode="Edit" and InStr(l_ModeOptions,"Apply"))
        gui %s_GUI%:Add                                             ;-- Button3
           ,Button
           ,% ""
                . "x+" . l_MarginX . A_Space
                . "wp hp "
                . "+Disabled "          ;-- Start off disabled
                . "gLVM_IMGUI_Apply "
           ,&Apply
     else ;-- All other conditions
        gui %s_GUI%:Add
           ,Button
           ,% ""
                . "x+" . l_MarginX . A_Space
                . "wp hp "
                . "+Hidden "

    ;-- Up/Down
    if (l_Mode="Edit" or l_Mode="View") and (InStr(l_ModeOptions,"UpDown"))
        {
        gui %s_GUI%:Font,,Webdings
        gui %s_GUI%:Add                                             ;-- Button5
           ,Button
           ,% ""
                . "x+" l_MarginX*2 . A_Space
                . "hp "
                . "gLVM_IMGUI_Up "
           ,5

        gui %s_GUI%:Add                                             ;-- Button6
           ,Button
           ,% ""
                . "x+0 hp "
                . "gLVM_IMGUI_Down "
           ,6

        gui %s_GUI%:Font
        }

    ;-- If l_Mode=View, reset focus
    if (l_Mode="View")
        GUIControl %s_GUI%:Focus,LVM_IMGUI_Save

    ;[===========]
    ;[  Show it  ]
    ;[===========]
    if p_Owner
        {
        gui %s_GUI%:Show,AutoSize Hide,%p_Title%
            ;-- Render but don't show

        MoveChildWindow(p_Owner,s_GUI,p_Position . " Show")
            ;-- Move (according to p_Position) and show window
        }
     else
        gui %s_GUI%:Show,AutoSize,%p_Title%

    ;[=====================]
    ;[  Loop until window  ]
    ;[      is closed      ]
    ;[=====================]
    Loop
        {
        Sleep 50  ;-- Relatively short sleep to support responsive hotkeys

        ;-- Break if window has closed
        IfWinNotExist ahk_id %hLVM_IMGUI%
            Break

        ;-- Process command
        if LVM_IMGUI_Command
            {
            gosub LVM_IMGUI_%LVM_IMGUI_Command%
            LVM_IMGUI_Command:=""
            }
        }

    ;[====================]
    ;[  Return to sender  ]
    ;[====================]
    Return l_Return
        ;-- End of LVM_ItemManagerGUI processing


    ;************************************
    ;*                                  *
    ;*                                  *
    ;*        LVM_ItemManagerGUI        *
    ;*            Subroutines           *
    ;*                                  *
    ;*                                  *
    ;************************************
    ;******************************
    ;*                            *
    ;*         Apply/Save         *
    ;*    (LVM_ItemManagerGUI)    *
    ;*                            *
    ;******************************
    LVM_IMGUI_Apply:
    LVM_IMGUI_Save:
    LVM_IMGUI_SaveAndExit:

    ;-- Bounce if Apply routine is called but not in "Edit" mode.
    ;
    ;   Note 1: This can occur if a shortcut attached to the Apply routine is
    ;   called while in a mode that is not supported.
    ;
    ;   Note 2: This test is performed before checking if "View" mode just in
    ;   case the shortcut was called while in the "View" mode.
    ;
    if (InStr(A_ThisLabel,"Apply") and l_Mode<>"Edit")
        {
        SoundPlay *-1  ;-- System default sound
        return
        }

    ;-- If in "View" mode, skip all post-processing.
    if (l_Mode="View")
        {
        l_Return:=-2
        gosub LVM_IMGUI_Exit
        return
        }

    ;-- Initialize
    l_SaveError:=False

    ;-- If specified, give the handler a chance to check/update the data
    if IsFunc(p_Handler)
        {
        ;-- Temporarily disable the g-Label for all Edit controls
        Loop Parse,p_Column,`,
            GUIControl %s_GUI%:-g,Edit%A_Index%

        ;-- Call the handler for every field
        gui +OwnDialogs
        l_RequestID:=A_TickCount
        Loop Parse,p_Column,`,
            {
            ;-- Get the handle to the Edit control
            GUIControlGet hEdit,%s_GUI%:hWnd,Edit%A_Index%

            ;-- Call the handler
            if %p_Handler%(hLVM_IMGUI,l_RequestID,l_Mode,hLV,l_Item,A_LoopField,hEdit)
                {
                l_SaveError:=True
                Break
                }
            }

        ;-- Restore the g-Label for all Edit controls
        Loop Parse,p_Column,`,
            GUIControl %s_GUI%:+gLVM_IMGUI_EditAction,Edit%A_Index%

        ;-- Should I stay or should I go?
        if l_SaveError
            Return
        }

    ;-- Create a new record if needed
    if l_Mode in Add,Copy,Insert
        {
        ;-- Identify/Update target item
        l_TargetItem:=l_Item

        if (l_Mode="Add")
            l_TargetItem:=MAXINT

        if (l_Mode="Copy" and l_ModeOptions<>"Before")
            l_TargetItem++  ;-- This is the default for "Copy"

        if (l_Mode="Insert" and l_ModeOptions="After")
            l_TargetItem++

        ;-- Create a blank record in the specified location
        l_Item:=LVM_InsertItem(hLV,l_TargetItem)
    
        ;-- Failed to create?
        if (l_Item=-1)
            {
            outputdebug,
               (ltrim join`s
                Function: %A_ThisFunc% -
                Failure to insert item %l_TargetItem%.
               )

            l_Return:=-1
            gosub LVM_IMGUI_Exit
            return
            }
        }

    ;-- Update changed text
    Loop Parse,p_Column,`,
        {
        ;-- Any change to the field?
        SendMessage EM_GETMODIFY,0,0,Edit%A_Index%
        if not ErrorLevel
            Continue

        ;-- Update target
        GUIControlGet,l_Text,%s_GUI%:,% "Edit" . A_Index
        LVM_SetItemText(hLV,l_Item,A_LoopField,l_Text)

        ;-- Reset Modify flag
        SendMessage EM_SETMODIFY,False,0,Edit%A_Index%
        }

    ;-- Update l_Return
    if l_Item not in %l_Return%
        l_Return.=(StrLen(l_Return) ? ",":"") . l_Item

    ;-- Reset l_EditModify flag
    l_EditModify:=False

    ;----------------------
    ;-- Apply button stuff
    ;----------------------
    if A_ThisLabel Contains Apply
        {
        ;-- Disable buttons
;;;;;        GUIControl %s_GUI%:Disable,%s_SaveButtonClassNN%
        GUIControl %s_GUI%:Disable,%s_ApplyButtonClassNN%
    
        ;-- If keyboard focus has been lost because the user clicked on the
        ;   Apply button (which is now disabled), set focus on the Cancel button
        ;   so that keyboard navigation (left, right, up, down) and the Escape
        ;   key will work.
        GUIControlGet l_FocusedControl,%s_GUI%:Focus
        if l_FocusedControl is Space
            GUIControl %s_GUI%:Focus,%s_CancelButtonClassNN%
        }

    ;-- Shut it down?
    if A_ThisLabel Contains Exit
        gosub LVM_IMGUI_Exit

    return


    ;******************************
    ;*                            *
    ;*         Edit Action        *
    ;*    (LVM_ItemManagerGUI)    *
    ;*                            *
    ;******************************
    LVM_IMGUI_EditAction:
;;;;;    outputdebug Subroutine: %A_ThisLabel%

    ;-- Set EditModify flag
    l_EditModify:=True
    
    ;-- Enable button(s)
    SetTimer LVM_IMGUI_EnableButtons,150
    return


    ;******************************
    ;*                            *
    ;*       Enable buttons       *
    ;*    (LVM_ItemManagerGUI)    *
    ;*                            *
    ;******************************
    LVM_IMGUI_EnableButtons:
;;;;;    outputdebug Subroutine: %A_ThisLabel%
    SetTimer %A_ThisLabel%,Off
;;;;;    GUIControl %s_GUI%:Enable,%s_SaveButtonClassNN%
    GUIControl %s_GUI%:Enable,%s_ApplyButtonClassNN%
    return


    ;******************************
    ;*                            *
    ;*     Up/Top/Down/Bottom     *
    ;*    (LVM_ItemManagerGUI)    *
    ;*                            *
    ;******************************
    LVM_IMGUI_Up:
    LVM_IMGUI_Top:
    LVM_IMGUI_Down:
    LVM_IMGUI_Bottom:

    ;-- Bounce if this command is not valid for this mode
    if not ((l_Mode="Edit" or l_Mode="View") and (InStr(l_ModeOptions,"UpDown")))
        return

    ;-- Any changes?
    if l_EditModify
        {
        ;-- Record has been modified. Confirm request.
        gui +OwnDialogs
        MsgBox
            ,0x23   ;-- 0x3 (Yes/No/Cancel buttons) + 0x20 ("?" icon)
            ,Confirmation,
               (ltrim join`s
                This record has been modified.  Save the changes before
                continuing?  %A_Space%
               )
    
        ;-- Yes?
        IfMsgBox Yes
            {
            gosub LVM_IMGUI_Save
            if l_SaveError
                return
            }

        ;-- Cancel
        IfMsgBox Cancel
            return

        ;-- All other actions fall through
        }
    
    ;-- Update l_Item
    if A_ThisLabel Contains Up,Top
        {
        ;-- Already at the top?
        if (l_Item=0)
            {
            SoundPlay *-1  ;-- System default sound
            return
            }

        if A_ThisLabel Contains Top
            l_Item:=0
         else
            l_Item--
        }
        
    if A_ThisLabel Contains Down,Bottom
        {
        l_ItemCount:=LVM_GetItemCount(hLV)

        ;-- Already at the bottom?
        if (l_Item=l_ItemCount-1)
            {
            SoundPlay *-1  ;-- System default sound
            return
            }

        if A_ThisLabel Contains Bottom
            l_Item:=l_ItemCount-1
         else
            l_Item++
        }

    ;-- Load data
    Loop Parse,p_Column,`,
        {
        ;-- Temporarily disable the g-Label for the Edit control
        GUIControl %s_GUI%:-g,Edit%A_Index%

        ;-- Get text
        l_Text:=LVM_GetItemText(hLV,l_Item,A_LoopField)

        ;-- Update text field
        SendMessage WM_SETTEXT,0,&l_Text,% "Edit" . A_Index

        ;-- Reset Modify flag
        SendMessage EM_SETMODIFY,False,0,Edit%A_Index%

        ;-- Re-enable the g-Label for the Edit control
        GUIControl %s_GUI%:+gLVM_IMGUI_EditAction,Edit%A_Index%
        }

    ;-- Reset flags
    l_EditModify:=False

    ;-- Enable/Disable buttons
;;;;;    GUIControl %s_GUI%:Disable,%s_SaveButtonClassNN%
    GUIControl %s_GUI%:Disable,%s_ApplyButtonClassNN%

    ;-- If keyboard focus has been lost because the Apply button is now
    ;   disabled (unlikely but possible), set focus on the Cancel button so that
    ;   keyboard navigation (left, right, up, down) and the Escape key will
    ;   work.
    GUIControlGet l_FocusedControl,%s_GUI%:Focus
    if l_FocusedControl is Space
        GUIControl %s_GUI%:Focus,%s_CancelButtonClassNN%

    ;-- If requested, track new item
    if Instr(l_ModeOptions,"Track")
        {
        if not LVM_GetStyle(hLV) & LVS_SINGLESEL          ;-- Multiple items can be selected
            LVM_SetItemState(hLV,-1,0,LVIS_SELECTED)      ;-- Unselect all

        LVM_ModifyItem(hLV,l_Item,"+Select +Focus +Vis")  ;-- Track
        }

    return


    ;******************************
    ;*                            *
    ;*    Exit without saving?    *
    ;*    (LVM_ItemManagerGUI)    *
    ;*                            *
    ;******************************
    LVM_IMGUI_Escape:
    LVM_IMGUI_Close:

    ;-- No changes?
    if not l_EditModify
        {
        if not l_Return  ;-- Apply button never pressed
            l_Return:=-2

        gosub LVM_IMGUI_Exit
        return
        }

    ;-- Record has been modified. Confirm Escape/Cancel/Close
    gui +OwnDialogs
    MsgBox
        ,0x23   ;-- 0x3 (Yes/No/Cancel buttons) + 0x20 ("?" icon)
        ,Confirmation
        ,This record has been modified.  Save the changes?  %A_Space%

    ;-- Yes?
    IfMsgBox Yes
        gosub LVM_IMGUI_SaveAndExit

    ;-- No?
    IfMsgBox No
        {
        l_Item:=-2
        gosub LVM_IMGUI_Exit
        }
    
    return
    

    ;******************************
    ;*                            *
    ;*        Close up shop       *
    ;*    (LVM_ItemManagerGUI)    *
    ;*                            *
    ;******************************
    LVM_IMGUI_Cancel:

    ;-- Apply button never pressed?
    if not l_Return
        l_Return:=-2


    LVM_IMGUI_Exit:

    ;-- Enable the Owner window
    if p_Owner Between 1 and 99
        gui %p_Owner%:-Disabled

    ;-- Destroy the LVM_IMGUI window so that the window can be reused
    gui %s_GUI%:Destroy
    s_GUI:=0
    return
        ;-- End of LVM_ItemManagerGUI subroutines
        ;-- End of LVM_ItemManagerGUI function
    }


;**************************************
;*                                    *
;*                                    *
;*               Hotkeys              *
;*        (LVM_ItemManagerGUI)        *
;*                                    *
;*                                    *
;**************************************
#IfWinActive ahk_group LVM_IMGUI_Group
!Up::   LVM_IMGUI_Command:="Up"
^!Up::  LVM_IMGUI_Command:="Top"
!Down:: LVM_IMGUI_Command:="Down"
^!Down::LVM_IMGUI_Command:="Bottom"
^s::    LVM_IMGUI_Command:="Apply"
    ;-- Note: Native is not used here to avoid the default system sound
#IfWinActive
