param([string]$Editor)
$ErrorActionPreference = 'Stop'
function Test-LocalEditorHash([string]$Path) {
    $Stream = [IO.File]::OpenRead($Path)
    try {
        $Algorithm = [Security.Cryptography.SHA256]::Create()
        try { return [BitConverter]::ToString($Algorithm.ComputeHash($Stream)).Replace('-','') }
        finally { $Algorithm.Dispose() }
    } finally { $Stream.Dispose() }
}
if (-not $Editor) { $Editor = $env:UNITY_EDITOR_PATH }
if (-not $Editor) {
    $Editor = Join-Path $env:ProgramFiles 'Unity\Hub\Editor\6000.6.12f1\Editor\Unity.exe'
    $LocalEditor = Join-Path $PSScriptRoot '..\..\Editor52\Editor\Unity.exe'
    if (!(Test-Path -LiteralPath (Join-Path (Split-Path $Editor) 'Data\Resources\Licensing\Client\Unity.Licensing.Client.exe')) -and
        (Test-Path -LiteralPath $LocalEditor) -and
        (Test-LocalEditorHash $LocalEditor) -eq '4A3A05B0095CCC85AD38A8AC001C634BEB263DDCD6AEC3E8069DD8047FA45A3D') {
        $Editor = $LocalEditor
    }
}
$Editor = (Resolve-Path -LiteralPath $Editor).Path
$Data = Join-Path (Split-Path -Parent $Editor) 'Data'
foreach ($Item in @('Resources\Licensing\Client\Unity.Licensing.Client.exe',
                    'Managed\UnityEngine\UnityEngine.CoreModule.dll',
                    'Managed\UnityEngine\UnityEngine.PhysicsModule.dll',
                    'PlaybackEngines\WindowsStandaloneSupport')) {
    if (-not (Test-Path -LiteralPath (Join-Path $Data $Item))) {
        throw "Incomplete Unity installation. Missing $Item"
    }
}
$Core = Join-Path $Data 'Managed\UnityEngine\UnityEngine.CoreModule.dll'
[void][System.Reflection.AssemblyName]::GetAssemblyName($Core)
& (Join-Path $PSScriptRoot 'CheckAssets.ps1')
$Log = Join-Path $PSScriptRoot 'build.log'
$ArgsBuild = '-batchmode -nographics -quit -projectPath "{0}" -executeMethod Build52.Build -logFile "{1}"' -f $PSScriptRoot, $Log
$Process = Start-Process -FilePath $Editor -ArgumentList $ArgsBuild -WindowStyle Hidden -Wait -PassThru
if ($Process.ExitCode -ne 0 -or -not (Select-String -Path $Log -SimpleMatch 'KISARAGI BUILD OK' -Quiet)) {
    throw "Unity build failed. See $Log"
}
Write-Output (Join-Path $PSScriptRoot 'Builds\Kisaragi.exe')
