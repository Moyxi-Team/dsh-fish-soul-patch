' wechat-bridge-guard.vbs - run the one-shot bridge guard with no console window.
' wscript.exe is a GUI-subsystem binary, so the powershell child gets SW_HIDE.
Dim sh, dsh
Set sh = CreateObject("WScript.Shell")
' DSH root: %DSH_ROOT% if set, otherwise <user profile>\.dsh
dsh = sh.ExpandEnvironmentStrings("%DSH_ROOT%")
If dsh = "%DSH_ROOT%" Then dsh = sh.ExpandEnvironmentStrings("%USERPROFILE%") & "\.dsh"
sh.Run Replace("C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File %DSH_ROOT%\wechat-bridge-guard.ps1", "%DSH_ROOT%", dsh), 0, False
Set sh = Nothing
