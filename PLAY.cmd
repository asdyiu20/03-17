@echo off
setlocal
pushd "%~dp0" || exit /b 1
echo KISARAGI / 03:17   -   Windows x64
powershell.exe -NoLogo -NoProfile -ExecutionPolicy RemoteSigned -File ".\Windows\Prepare.ps1"
if errorlevel 1 goto failed
start "" /D "%CD%\Play-0.60" "%CD%\Play-0.60\Kisaragi.exe"
popd
exit /b 0
:failed
echo Please extract the entire game ZIP to a new folder first.
pause
popd
exit /b 1
