' start-fish-stack-now.vbs - manual one-click fallback.
' Normal path: DSH starts -> boot hook (boot-hooks.mjs) -> app-triggered-boot.ps1 -> both watchdogs.
' If that hook ever fails, double-click this file to bring the whole stack up by hand.
' Both watchdogs are single-instance (named mutex), so running this twice is harmless.
Dim sh, dsh
Set sh = CreateObject("WScript.Shell")
' DSH root: %DSH_ROOT% if set, otherwise <user profile>\.dsh
dsh = sh.ExpandEnvironmentStrings("%DSH_ROOT%")
If dsh = "%DSH_ROOT%" Then dsh = sh.ExpandEnvironmentStrings("%USERPROFILE%") & "\.dsh"
sh.Run Replace("C:\Windows\System32\wscript.exe //B //Nologo ""%DSH_ROOT%\fish-stack-watchdog.vbs""", "%DSH_ROOT%", dsh), 0, False
sh.Run Replace("C:\Windows\System32\wscript.exe //B //Nologo ""%DSH_ROOT%\wechat-stack-watchdog.vbs""", "%DSH_ROOT%", dsh), 0, False
Set sh = Nothing
