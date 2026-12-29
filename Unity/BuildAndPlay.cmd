@echo off
setlocal
cd /d "%~dp0" || exit /b 1
set "UNITY=%~1"
if not defined UNITY set "UNITY=%ProgramFiles%\Unity\Hub\Editor\6000.6.12f1\Editor\Unity.exe"
if not exist "%UNITY%" goto :editor
for %%I in ("%UNITY%") do set "DATA=%%~dpIData"
if not exist "%DATA%\Resources\Licensing\Client\Unity.Licensing.Client.exe" goto :editor
if not exist "%DATA%\PlaybackEngines\WindowsStandaloneSupport\Variations\win64_player_nondevelopment_mono\UnityPlayer.dll" goto :editor
if not exist "Assets\StreamingAssets\Kisaragi.bin" (
    powershell.exe -NoProfile -File "%CD%\Prepare.ps1"
    if errorlevel 1 goto :data
)
powershell.exe -NoProfile -Command "if ((Get-FileHash -LiteralPath 'Assets\StreamingAssets\Kisaragi.bin').Hash -ne '9F3FDFD8FDE69246194DAA60527888E0BF45E7850D8F6A60DD72E75E7CF91882') { exit 1 }"
if errorlevel 1 goto :data
echo Building 03:17 v0.52 in Unity. Please wait...
set "LOG=%CD%\player-build-%RANDOM%.log"
start "" /wait "%UNITY%" -batchmode -nographics -quit -projectPath "%CD%" -executeMethod Build52.Build -logFile "%LOG%"
if errorlevel 1 goto :fail
findstr /c:"KISARAGI BUILD OK" "%LOG%" >nul || goto :fail
if not exist "Builds\Kisaragi.exe" goto :fail
start "" /d "%CD%\Builds" "%CD%\Builds\Kisaragi.exe"
exit /b 0
:editor
echo Unity 6000.6.12f1 or Windows Build Support is missing. Drag Unity.exe onto BuildAndPlay.cmd to select another installation.
goto :stop
:data
echo Game data check failed. Extract the full repository, then run Prepare.ps1.
goto :stop
:fail
echo Close this project in Unity and check your license in Unity Hub.
echo Build log: "%LOG%"
:stop
pause
exit /b 1
