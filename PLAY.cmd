@echo off
setlocal
pushd "%~dp0Game" || goto missing
if not exist "Kisaragi.exe" goto missing
if not exist "Kisaragi_Data\Managed\Assembly-CSharp.dll" goto missing
start "" "Kisaragi.exe"
popd
exit /b 0
:missing
echo Please extract the entire ZIP to a new folder before running PLAY.cmd.
pause
exit /b 1
