@echo off
chcp 65001 >nul
setlocal
rem Cai server tu chay ngam moi khi dang nhap Windows. Khong can quyen Admin.
rem Cach lam: tao shortcut trong thu muc Startup, shortcut goi run-hidden.vbs de chay server an cua so.

where node >nul 2>nul
if errorlevel 1 (
  echo Chua co Node.js. Tai tai https://nodejs.org roi chay lai file nay.
  pause
  exit /b 1
)

set "LNK=%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup\Dua Ngua server.lnk"
set "VBSFILE=%~dp0run-hidden.vbs"
set "AUTODIR=%~dp0"

powershell -NoProfile -ExecutionPolicy Bypass -Command "$s = (New-Object -ComObject WScript.Shell).CreateShortcut($env:LNK); $s.TargetPath = Join-Path $env:WINDIR 'System32\wscript.exe'; $s.Arguments = [char]34 + $env:VBSFILE + [char]34; $s.WorkingDirectory = $env:AUTODIR; $s.Description = 'Server game Dua Ngua'; $s.Save()"
if not exist "%LNK%" (
  echo Khong tao duoc shortcut trong thu muc Startup.
  pause
  exit /b 1
)

rem Chay luon bay gio, khong can doi khoi dong lai.
wscript "%VBSFILE%"
timeout /t 3 >nul

echo.
echo Da cai xong! Server dang chay ngam va se tu bat moi khi ban dang nhap may.
echo Mo http://localhost:7101 de kiem tra. Link gui cho moi nguoi:
echo.
type "%~dp0server.log" 2>nul
echo.
echo Muon go: chay uninstall-windows.bat
pause
