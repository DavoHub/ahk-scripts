#SingleInstance force
if !InStr(A_AhkPath, "_UIA.exe") {
	newPath := RegExReplace(A_AhkPath, "\.exe", "U" (32 << A_Is64bitOS) "_UIA.exe")
		Run % StrReplace(DllCall("Kernel32\GetCommandLine", "Str"), A_AhkPath, newPath)
			ExitApp
			} 


#B::
Run, ms-settings:bluetooth
return





^#H::
Run, ms-settings:network-mobilehotspot
Return





full_command_line := DllCall("GetCommandLine", "str")
if not (A_IsAdmin or RegExMatch(full_command_line, " /restart(?!\S)")){
    try
        Run *RunAs "%A_AhkPath%" /restart "%A_ScriptFullPath%"
    ExitApp
}

#+B::ToggleBluetooth()

ToggleBluetooth() {
    static t := True
    t := !t
    Run % "PowerShell -Command ""(Get-PnpDevice -Class Bluetooth).Where({$_.Status " (t ? "-ne 'OK'}) | Enable" : "-eq 'OK'}) | Disable") "-PnpDevice -Confirm:$false""", , Hide
}












;old way to toggle bluetooth, nostolgic and one of my first scripts, implemented on the school computer
/*
#+B::
Run, ms-settings:bluetooth
WinWaitActive, Settings ahk_class ApplicationFrameWindow ahk_exe ApplicationFrameHost.exe,, 6
If !ErrorLevel {
 Sleep, 200
 Send {Tab}
 
 Send {Tab}
 
 Send {Tab}
 
 Send {space}
 Sleep, 1000
 WinClose
} Else MsgBox, 48, Error, An error occurred while waiting for the window.
Return
*/





;POWERSHELL SCRIPT:     (winwaitactive powershell)
/*

[CmdletBinding()] Param (
    [Parameter(Mandatory=$true)][ValidateSet('Off', 'On')][string]$BluetoothStatus
)
If ((Get-Service bthserv).Status -eq 'Stopped') { Start-Service bthserv }
Add-Type -AssemblyName System.Runtime.WindowsRuntime
$asTaskGeneric = ([System.WindowsRuntimeSystemExtensions].GetMethods() | ? { $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1' })[0]
Function Await($WinRtTask, $ResultType) {
    $asTask = $asTaskGeneric.MakeGenericMethod($ResultType)
    $netTask = $asTask.Invoke($null, @($WinRtTask))
    $netTask.Wait(-1) | Out-Null
    $netTask.Result
}
[Windows.Devices.Radios.Radio,Windows.System.Devices,ContentType=WindowsRuntime] | Out-Null
[Windows.Devices.Radios.RadioAccessStatus,Windows.System.Devices,ContentType=WindowsRuntime] | Out-Null
Await ([Windows.Devices.Radios.Radio]::RequestAccessAsync()) ([Windows.Devices.Radios.RadioAccessStatus]) | Out-Null
$radios = Await ([Windows.Devices.Radios.Radio]::GetRadiosAsync()) ([System.Collections.Generic.IReadOnlyList[Windows.Devices.Radios.Radio]])
$bluetooth = $radios | ? { $_.Kind -eq 'Bluetooth' }
[Windows.Devices.Radios.RadioState,Windows.System.Devices,ContentType=WindowsRuntime] | Out-Null
Await ($bluetooth.SetStateAsync($BluetoothStatus)) ([Windows.Devices.Radios.RadioAccessStatus]) | Out-Null

*/