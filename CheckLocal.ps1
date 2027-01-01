param([string]$Mode="nightTest",[string]$Folder="Check62",[string]$Player="Game")
$ErrorActionPreference="Stop"
$env:DOTNET_CLI_TELEMETRY_OPTOUT='1'
$env:DOTNET_CLI_WORKLOAD_UPDATE_NOTIFY_DISABLE='true'
$Game=Join-Path $PSScriptRoot $Player
$Managed=Join-Path $Game 'Kisaragi_Data\Managed'
if($Player -eq "Game"){
    $Sdk = Join-Path (Split-Path (Get-Command dotnet).Source) 'sdk'
    $Compiler = Get-ChildItem "$Sdk\*\Roslyn\bincore\csc.dll" | Sort-Object LastWriteTime -Descending | Select-Object -First 1 -ExpandProperty FullName
    if(!$Compiler){throw 'Roslyn not found'}
    $Refs = Get-ChildItem -LiteralPath $Managed -Filter '*.dll' | Where-Object { $_.Name -match '^(mscorlib|netstandard|System|System\.Core|UnityEngine(\..+)?)\.dll$' } | ForEach-Object { '/reference:' + $_.FullName }
    $Sources = Get-ChildItem -LiteralPath "$PSScriptRoot\Unity\Assets" -Filter '*.cs' | ForEach-Object { $_.FullName }
    & dotnet exec $Compiler /noconfig /nostdlib+ /target:library /langversion:9 /optimize+ /deterministic+ /utf8output "/out:$Managed\Assembly-CSharp.dll" $Refs $Sources
    if($LASTEXITCODE -ne 0){ throw "compile error" }
}
$out=Join-Path $PSScriptRoot $Folder
New-Item -ItemType Directory -Force -Path $out|Out-Null
$log=Join-Path $out "$Mode.log"
$p=Start-Process -FilePath "$Game\Kisaragi.exe" -WindowStyle Hidden -WorkingDirectory $out -ArgumentList "-$Mode -screen-fullscreen 0 -screen-width 960 -screen-height 540 -force-d3d11 -logFile ""$log""" -PassThru
if(!$p.WaitForExit(150000)){$p.Kill();throw 'timeout'}
Get-Content $log |Select-String 'Exception|Failure|ERROR|OK|CHECK62|FIX62'
$expected=@{echo67='ECHO67 OK';nightTest='KISARAGI NATIVE OK';compare61='REFERENCE CAPTURES OK';bounds62='BOUNDARY OK';side63='GAIT63 OK';field64='FIELD64 OK';danger65='DANGER65 OK';street66='STREET66 OK'}
if(!$expected.ContainsKey($Mode) -or $p.ExitCode -ne 0 -or !(Select-String -Quiet -SimpleMatch -Pattern $expected[$Mode] -Path $log)) {throw "Test failed $log"}
