@echo off
setlocal

set "PROJECT_DIR=%~dp0"
cd /d "%PROJECT_DIR%"
if errorlevel 1 (
  echo Could not open the project folder.
  pause
  exit /b 1
)

where node.exe >nul 2>&1
if errorlevel 1 (
  echo Node.js is required. Install it from https://nodejs.org/
  pause
  exit /b 1
)

where npm.cmd >nul 2>&1
if errorlevel 1 (
  echo npm was not found. Reinstall Node.js or fix your PATH.
  pause
  exit /b 1
)

if not defined NGROK_EXE (
  if exist "%PROJECT_DIR%ngrok.exe" (
    set "NGROK_EXE=%PROJECT_DIR%ngrok.exe"
  ) else (
    set "NGROK_EXE=ngrok.exe"
  )
)

where "%NGROK_EXE%" >nul 2>&1
if errorlevel 1 (
  echo ngrok was not found.
  echo Install ngrok or place ngrok.exe beside this file.
  echo Configure your ngrok authtoken with: ngrok config add-authtoken YOUR_NGROK_AUTHTOKEN
  pause
  exit /b 1
)

where curl.exe >nul 2>&1
if errorlevel 1 (
  echo curl.exe is required to check that the preview server is ready.
  pause
  exit /b 1
)

echo Building the production website...
call npm.cmd run build
if errorlevel 1 (
  echo The production build failed.
  pause
  exit /b 1
)

echo Starting the production preview on 127.0.0.1:4173...
start "TRS Preview Server - 4173" /min cmd.exe /k "cd /d ""%PROJECT_DIR%"" && call npm.cmd run preview -- --host 127.0.0.1 --port 4173 --strictPort"

set /a attempts=0
:wait_for_preview
curl.exe --fail --silent --output nul http://127.0.0.1:4173/ >nul 2>&1
if not errorlevel 1 goto preview_ready
set /a attempts+=1
if %attempts% GEQ 30 (
  echo The preview server did not start on port 4173.
  echo Close the preview server window and check whether the port is already in use.
  pause
  exit /b 1
)
timeout /t 1 /nobreak >nul
goto wait_for_preview

:preview_ready
echo.
echo Starting the public ngrok tunnel.
echo Keep this window and the preview server window open.
echo The public URL will appear in the ngrok output.
echo.
"%NGROK_EXE%" http --host-header=rewrite http://127.0.0.1:4173

echo.
echo ngrok stopped. Close the preview server window to stop the local preview.
pause
