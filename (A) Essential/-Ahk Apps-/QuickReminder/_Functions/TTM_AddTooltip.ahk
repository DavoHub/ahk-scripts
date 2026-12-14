;------------------------------
;
; Function: TTM_AddToolTip
;
; Description:
;
;   Specialty function to add, update, or remove tooltips to/from GUI controls.
;   See the *Remarks* section for more information.
;
; Parameters:
;
;   hControl - Handle to a GUI control.
;
;   p_Text - Tooltip text.  Set to null to remove the tooltip for the specified
;       control.
;
; Returns:
;
;   Handle to the tooltip control.
;
; Calls To Other Functions:
;
; * <TTM_AddTool>
; * <TTM_CreateTooltip>
; * <TTM_DelTool>
; * <TTM_IsToolRegistered>
; * <TTM_UpdateTipText>
;
; Remarks:
;
; * This function acomplishes this task by creating a single Tooltip control
;   and then create, updates, or delete tools which are attached to the
;   individual GUI controls.
;
; * This function returns the handle to the Tooltip control so that, if desired,
;   additional actions can be performed on the Tooltip control outside of this
;   function.  Once created, this function reuses the same Tooltip control.
;   If the tooltip control is destroyed outside of this function, subsequent
;   calls to this function will fail.  If desired (but not required), the
;   tooltip control can be destroyed just before the script ends.
;
; * Using the TTM library, significant changes (color, font, delay times, tip
;   width, etc.) can be made to the tooltip control after this function is
;   called for the first time.  However, customization will affect _all_
;   tooltips created using this function.  Do not use this function if the
;   customization requirements are more complex.
;
; Credit:
;
; * This function is based on the "AddTooltip" function developed by
;   *Superfraggle*.
;   Post: <http://www.autohotkey.com/board/topic/27670-add-tooltips-to-controls/>
;
;-------------------------------------------------------------------------------
TTM_AddToolTip(hControl,p_Text="")
    {
    Static hTT

    ;-- Tooltip control exists?
    if not hTT
        hTT:=TTM_CreateTooltip()

    ;-- Tool already registered?
    if TTM_IsToolRegistered(hTT,hControl)
        {
        if StrLen(p_Text)
            TTM_UpdateTipText(hTT,hControl,0,p_Text)
         else
            TTM_DelTool(hTT,hControl)
        }
     else
        if StrLen(p_Text)
            TTM_AddTool(hTT,hControl,0,p_Text)

    ;-- Return to sender
    Return hTT
    }
