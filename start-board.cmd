@echo off
rem devsap: start the board server and the Cloudflare tunnel, each in its own window (double-click to run).
rem Windows open minimized on the taskbar. Skips whatever is already running. Closing a window stops that part.
cd /d "%~dp0"

netstat -ano | findstr /r /c:":3300 .*LISTENING" >nul
if errorlevel 1 (
  start "devsap board server" /min cmd /k "cd /d "%~dp0" && npm start"
) else (
  echo board server already running on :3300
)

powershell -NoProfile -Command "exit [int](-not (Get-CimInstance Win32_Process | Where-Object { $_.Name -eq 'cloudflared.exe' -and $_.CommandLine -like '*localhost:3300*' }))"
if errorlevel 1 (
  if not exist data mkdir data
  start "devsap tunnel" /min "C:\Program Files (x86)\cloudflared\cloudflared.exe" tunnel --no-autoupdate --logfile "%~dp0data\tunnel.log" --url http://localhost:3300
) else (
  echo tunnel to :3300 already running
)
timeout /t 3 >nul
