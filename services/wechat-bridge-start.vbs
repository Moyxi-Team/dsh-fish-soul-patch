' wechat-bridge-start.vbs - launch the bridge launcher with no console window.
' wscript.exe is a GUI-subsystem binary: the powershell child gets SW_HIDE, so the node
' bridge never shows a window or a taskbar entry. Paths have no spaces, so no extra quotes.
Dim sh, dsh
Set sh = CreateObject("WScript.Shell")
' DSH root: %DSH_ROOT% if set, otherwise <user profile>\.dsh
dsh = sh.ExpandEnvironmentStrings("%DSH_ROOT%")
If dsh = "%DSH_ROOT%" Then dsh = sh.ExpandEnvironmentStrings("%USERPROFILE%") & "\.dsh"
sh.Run Replace("C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File %DSH_ROOT%\wechat-bridge-start.ps1", "%DSH_ROOT%", dsh), 0, False
Set sh = Nothing
