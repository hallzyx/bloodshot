@echo off
setlocal
set "id={A5B4D501-87BD-46B2-9F0F-1BDE9F0C1985}"
set "base=HKCU\Software\Classes\CLSID"
set "cam=%base%\{860BB310-5D01-11D0-BD3B-00A0C911CE86}\Instance\%id%"
reg query "%cam%" /reg:64 >nul 2>&1 && reg delete "%cam%" /f /reg:64
reg query "%base%\%id%" /reg:64 >nul 2>&1 && reg delete "%base%\%id%" /f /reg:64
echo Reinicia las aplicaciones que estaban usando Bloodshot Camera.
if not "%1"=="--quiet" pause
