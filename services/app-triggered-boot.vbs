' app-triggered-boot.vbs - windowless launcher for app-triggered-boot.ps1.
' The DSH boot hook spawns wscript.exe on this file; going through VBS avoids the
' console window that a direct powershell.exe spawn produces under Electron.
Dim sh, dsh
Set sh = CreateObject("WScript.Shell")
' DSH root: %DSH_ROOT% if set, otherwise <user profile>\.dsh
dsh = sh.ExpandEnvironmentStrings("%DSH_ROOT%")
If dsh = "%DSH_ROOT%" Then dsh = sh.ExpandEnvironmentStrings("%USERPROFILE%") & "\.dsh"
sh.Run Replace("powershell.exe -NoProfile -NonInteractive -WindowStyle Hidden -ExecutionPolicy Bypass -File ""%DSH_ROOT%\app-triggered-boot.ps1""", "%DSH_ROOT%", dsh), 0, False
Set sh = Nothing
