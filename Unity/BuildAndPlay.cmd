@echo off
setlocal EnableExtensions DisableDelayedExpansion
cd /d "%~dp0" || exit /b 1
if "%~1"=="" if exist "Builds\night056.ready" if exist "Builds\Kisaragi.exe" if exist "Builds\Kisaragi_Data\Managed\Assembly-CSharp.dll" (
    call :hash "Builds\Kisaragi_Data\StreamingAssets\Residents.bytes" FA53EAC6CAE2D484270C1F0B11A17D9F4B6ACDE942C773F544DB5F863E0833E4
    if not errorlevel 1 call :hash "Builds\Kisaragi_Data\StreamingAssets\Kisaragi.bin" 84D32E691B7434EC7F69984A60CCD619A8D73C502D19F25CEF56249DF09BF04D
    if not errorlevel 1 goto :play
)
set "UNITY="
set "CHECK="
if /i "%~1"=="--check" set "CHECK=1"
if defined CHECK goto :auto
if "%~1"=="" goto :auto
call :candidate "%~f1"
if not defined UNITY goto :editor
goto :ready
:auto
if defined UNITY_EDITOR_PATH call :candidate "%UNITY_EDITOR_PATH%"
if not defined UNITY call :candidate "%ProgramFiles%\Unity\Hub\Editor\6000.6.12f1\Editor\Unity.exe"
if not defined UNITY call :candidate "%ProgramFiles%\Unity\Editor\Unity.exe"
if not defined UNITY call :portable "%CD%\..\..\Editor52\Editor\Unity.exe"
if not defined UNITY for /d %%D in ("%USERPROFILE%\Documents\Codex\*") do for /d %%W in ("%%~fD\*") do if not defined UNITY call :portable "%%~fW\Editor52\Editor\Unity.exe"
if defined UNITY goto :ready
if defined CHECK exit /b 2
echo Select Unity.exe from a complete Unity 6000.6.12f1 installation.
for /f "usebackq delims=" %%F in (`powershell.exe -STA -NoProfile -Command "Add-Type -AssemblyName System.Windows.Forms; $d=New-Object Windows.Forms.OpenFileDialog; $d.Title='Select Unity 6000.6.12f1'; $d.Filter='Unity Editor^|Unity.exe'; if($d.ShowDialog() -eq 'OK'){$d.FileName}"`) do call :candidate "%%F"
if not defined UNITY goto :editor
:ready
echo Editor: "%UNITY%"
call :hash "Assets\StreamingAssets\Kisaragi.bin" 9F3FDFD8FDE69246194DAA60527888E0BF45E7850D8F6A60DD72E75E7CF91882
if not errorlevel 1 if not exist "Assets\StreamingAssets\Kisaragi.053.bak" ren "Assets\StreamingAssets\Kisaragi.bin" "Kisaragi.053.bak"
if not exist "Assets\StreamingAssets\Kisaragi.bin" (
    echo Preparing the district, characters and sound...
    call :hash "..\Night0317\Night0317.exe" 582330ED96D4981BC408E6DB5CF2C46033C5E46C43254F229A6AB1EE1711F9EB
    if errorlevel 1 goto :data
    call :hash "..\Night0317\Night0317.pck" 8BE7E7A55D1F32352106CB4F750084A1EB3E8FF3D4F1055E1CFD8F26B67AC9F9
    if errorlevel 1 goto :data
    start "" /wait /d "%CD%\..\Night0317" "%CD%\..\Night0317\Night0317.exe" --headless --audio-driver Dummy --log-file ../Unity/conversion.log --quit-after 150 -- --convert52
    if errorlevel 1 goto :data
)
call :hash "Assets\StreamingAssets\Kisaragi.bin" 84D32E691B7434EC7F69984A60CCD619A8D73C502D19F25CEF56249DF09BF04D
if errorlevel 1 goto :data
call :hash "Assets\StreamingAssets\Residents.bytes" FA53EAC6CAE2D484270C1F0B11A17D9F4B6ACDE942C773F544DB5F863E0833E4
if errorlevel 1 goto :data
echo Editor, Windows support and game data OK.
if defined CHECK exit /b 0
echo Building 03:17 in Unity. Please wait...
set "LOG=%CD%\player-build-%RANDOM%.log"
start "" /wait "%UNITY%" -batchmode -nographics -quit -projectPath "%CD%" -executeMethod Build52.Build -logFile "%LOG%"
if errorlevel 1 goto :fail
findstr /c:"KISARAGI BUILD OK" "%LOG%" >nul || goto :fail
if not exist "Builds\Kisaragi.exe" goto :fail
> "Builds\night056.ready" echo 0.56
:play
start "" /d "%CD%\Builds" "%CD%\Builds\Kisaragi.exe"
exit /b 0
:hash
set "FILE_TO_CHECK=%~f1"
if not exist "%FILE_TO_CHECK%" exit /b 1
powershell.exe -NoProfile -Command "$ErrorActionPreference='Stop'; $s=[IO.File]::OpenRead($env:FILE_TO_CHECK); try {$sha=[Security.Cryptography.SHA256]::Create(); if([BitConverter]::ToString($sha.ComputeHash($s)).Replace('-','') -ne '%~2'){exit 1}} finally {$s.Dispose()}"
exit /b %errorlevel%
:portable
if not exist "%~f1" exit /b 1
call :hash "%~f1" 4A3A05B0095CCC85AD38A8AC001C634BEB263DDCD6AEC3E8069DD8047FA45A3D
if errorlevel 1 exit /b 1
:candidate
if not exist "%~f1" exit /b 1
set "DATA=%~dp1Data"
for %%M in ("Resources\Licensing\Client\Unity.Licensing.Client.exe" "PlaybackEngines\WindowsStandaloneSupport\Variations\win64_player_nondevelopment_mono\UnityPlayer.dll" "Managed\UnityEngine\UnityEngine.CoreModule.dll") do (
    if not exist "%DATA%\%%~M" exit /b 1
    for %%P in ("%DATA%\%%~M") do if %%~zP LSS 1 exit /b 1
)
set "UNITY=%~f1"
exit /b 0
:editor
echo Missing editor, licensing client or Windows support. Select the complete Editor folder.
goto :stop
:data
echo Game data check failed. Extract the full repository. Check Unity\conversion.log.
goto :stop
:fail
echo Unity could not build the game. Check Unity Hub and close any open copy of this project.
echo Build log: "%LOG%"
if exist "%LOG%" findstr /i /c:"error CS" /c:"Shader error" /c:"Unable to connect to the Unity Licensing Client" /c:"already open" "%LOG%"
:stop
if not defined CHECK pause
exit /b 1
