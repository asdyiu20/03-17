[CmdletBinding()]
param([switch]$Compile)
$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot
Set-Location -LiteralPath $Root
$Target = Join-Path $Root 'Play-0.60'
$Managed = Join-Path $Target 'Kisaragi_Data\Managed'
$Code = Join-Path $PSScriptRoot 'Assembly-CSharp.dll'
$Manifest = Join-Path $PSScriptRoot 'Assembly-CSharp.sha256'
$Bank = Join-Path $Root 'Unity\Assets\StreamingAssets'
$Assets = Join-Path $Target 'Kisaragi_Data\StreamingAssets'
$Expected = (Get-Content -LiteralPath "$PSScriptRoot\Runtime.sha256" -Raw).Trim()
function Check-File($File,$Hash) {
    if ((Get-FileHash -LiteralPath $File -Algorithm SHA256).Hash -ne $Hash) { throw "Damaged file: $File. Extract the entire ZIP into a new folder." }
}
if (!$Compile) {
    $Hash = (Get-Content -LiteralPath $Manifest -Raw).Trim()
    Check-File $Code $Hash
    if ((Test-Path -LiteralPath "$Target\ready.txt") -and (Get-Content -LiteralPath "$Target\ready.txt" -Raw).Trim() -eq "$Expected $Hash" -and (Test-Path -LiteralPath "$Target\Kisaragi.exe")) {
        Check-File "$Managed\Assembly-CSharp.dll" $Hash
        & "$Root\Unity\CheckAssets.ps1" -Root $Assets
        return
    }
}
& "$Root\Unity\CheckAssets.ps1" -Root $Bank
$Stage = Join-Path $Root ("unpack-" + [guid]::NewGuid().ToString('N'))
$Zip = $Stage + '.zip'
try {
    Write-Host 'Preparing Kisaragi for Windows...'
    $Output = [IO.File]::Create($Zip)
    try {
        foreach ($Part in (Get-ChildItem -LiteralPath $PSScriptRoot -Filter 'Runtime.??' -File | Sort-Object Name)) {
            if ($Part.Name -notmatch '^Runtime\.\d\d$') { continue }
            $InputFile = $Part.OpenRead()
            try { $InputFile.CopyTo($Output) } finally { $InputFile.Dispose() }
        }
    } finally { $Output.Dispose() }
    Check-File $Zip $Expected
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [IO.Compression.ZipFile]::ExtractToDirectory($Zip,$Stage)
    Copy-Item -LiteralPath $Bank -Destination "$Stage\Kisaragi_Data\StreamingAssets" -Recurse
    if ($Compile) {
        $Sdk = (dotnet --list-sdks | Select-Object -Last 1)
        if ($Sdk -notmatch '^(\S+) \[(.+)\]') { throw 'Install .NET SDK 8 or later to rebuild game code.' }
        $Compiler = Join-Path $Matches[2] "$($Matches[1])\Roslyn\bincore\csc.dll"
        $Refs = Get-ChildItem -LiteralPath "$Stage\Kisaragi_Data\Managed" -Filter '*.dll' | Where-Object { $_.Name -match '^(mscorlib|netstandard|System|System\.Core|UnityEngine(\..+)?)\.dll$' } | ForEach-Object { '/reference:' + $_.FullName }
        $Sources = Get-ChildItem -LiteralPath "$Root\Unity\Assets" -Filter '*.cs' | ForEach-Object { $_.FullName }
        & dotnet $Compiler /noconfig /nostdlib+ /target:library /langversion:9 /optimize+ /deterministic+ /utf8output "/out:$Code" $Refs $Sources
        if ($LASTEXITCODE -ne 0) { throw 'Game compilation failed.' }
        $Hash = (Get-FileHash -LiteralPath $Code -Algorithm SHA256).Hash
        Set-Content -LiteralPath $Manifest -Value $Hash -Encoding ascii
    }
    Copy-Item -LiteralPath $Code -Destination "$Stage\Kisaragi_Data\Managed\Assembly-CSharp.dll"
    Set-Content -LiteralPath "$Stage\ready.txt" -Value "$Expected $Hash" -Encoding ascii
    if (Test-Path -LiteralPath $Target) { throw 'Play-0.60 already exists. Extract to a fresh folder.' }
    Move-Item -LiteralPath $Stage -Destination $Target
} finally {
    if (Test-Path -LiteralPath $Zip) { Remove-Item -LiteralPath $Zip }
    if (Test-Path -LiteralPath $Stage) { Remove-Item -LiteralPath $Stage -Recurse -Force }
}
