@echo off
chcp 65001 >nul
setlocal
rem Go tu khoi dong va tat server dang chay ngam.
rem Chi tat dung tien trinh node do run-server.cmd cua thu muc nay sinh ra, khong dung toi node khac.

set "LNK=%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup\Dua Ngua server.lnk"
if exist "%LNK%" del "%LNK%"

set "RUNNER=%~dp0run-server.cmd"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$r = $env:RUNNER.ToLower(); $all = Get-CimInstance Win32_Process; $all | Where-Object { $_.Name -eq 'node.exe' } | ForEach-Object { $n = $_; $p = $all | Where-Object { $_.ProcessId -eq $n.ParentProcessId }; if ($p -and $p.CommandLine -and $p.CommandLine.ToLower().Contains($r)) { Stop-Process -Id $n.ProcessId -Force; Write-Host ('Da tat server, PID ' + $n.ProcessId) } }"

echo Da go tu khoi dong. Server se khong tu bat nua.
pause
