@echo off
setlocal
cd /d "%~dp0"
if not exist "BloodshotCamera.dll" exit /b 1
set "id={A5B4D501-87BD-46B2-9F0F-1BDE9F0C1985}"
set "base=HKCU\Software\Classes\CLSID"
set "cam=%base%\{860BB310-5D01-11D0-BD3B-00A0C911CE86}\Instance\%id%"
reg add "%base%\%id%" /ve /d "Bloodshot Camera" /f /reg:64 || goto error
reg add "%base%\%id%\InprocServer32" /ve /d "%~dp0BloodshotCamera.dll" /f /reg:64 || goto error
reg add "%base%\%id%\InprocServer32" /v ThreadingModel /d Both /f /reg:64 || goto error
reg add "%cam%" /v CLSID /d "%id%" /f /reg:64 || goto error
reg add "%cam%" /v FriendlyName /d "Bloodshot Camera" /f /reg:64 || goto error
echo Bloodshot Camera registrada para tu usuario. Reinicia el navegador o cliente.
goto end
:error
echo No se completo el registro. Usa Quitar.cmd para revertir los cambios.
:end
if not "%1"=="--quiet" pause
