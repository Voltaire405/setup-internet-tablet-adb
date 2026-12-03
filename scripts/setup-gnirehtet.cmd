@echo off
rem Doble-click: lanza el wizard setup-gnirehtet.sh con Git Bash.
chcp 65001 >nul
set "GITBASH=%ProgramFiles%\Git\bin\bash.exe"
if not exist "%GITBASH%" (
  echo No encuentro Git Bash en "%GITBASH%".
  echo Instala Git for Windows: winget install -e --id Git.Git
  pause
  exit /b 1
)
"%GITBASH%" "%~dp0setup-gnirehtet.sh"
echo.
pause
