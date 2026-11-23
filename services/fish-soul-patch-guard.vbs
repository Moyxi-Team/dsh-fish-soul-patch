' fish-soul-patch-guard.vbs - re-apply the dsh-fish-soul patch set after a DSH launch, silently.
' DSH runs a pnpm install on start-up and rewrites node_modules\dsh-fish-soul to the pristine
' upstream build, which silently drops every patch. Fired from app-triggered-boot.ps1.
Dim sh, dsh
Set sh = CreateObject("WScript.Shell")
' DSH root: %DSH_ROOT% if set, otherwise <user profile>\.dsh
dsh = sh.ExpandEnvironmentStrings("%DSH_ROOT%")
If dsh = "%DSH_ROOT%" Then dsh = sh.ExpandEnvironmentStrings("%USERPROFILE%") & "\.dsh"
sh.Run Replace("C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File %DSH_ROOT%\fish-soul-patch-guard.ps1", "%DSH_ROOT%", dsh), 0, False
Set sh = Nothing
