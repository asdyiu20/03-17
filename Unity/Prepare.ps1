$ErrorActionPreference = 'Stop'
$Archive = Join-Path $PSScriptRoot 'Assets\StreamingAssets\Kisaragi.bin'
$Expected = '9F3FDFD8FDE69246194DAA60527888E0BF45E7850D8F6A60DD72E75E7CF91882'
if (Test-Path -LiteralPath $Archive) {
    if ((Get-FileHash -LiteralPath $Archive).Hash -eq $Expected) { return }
    throw "Unrecognised local archive. Back up $Archive before regenerating it."
}
$Legacy = Join-Path (Split-Path -Parent $PSScriptRoot) 'Night0317'
$Converter = Join-Path $Legacy 'Night0317.exe'
$Pack = Join-Path $Legacy 'Night0317.pck'
if ((Get-FileHash -LiteralPath $Converter).Hash -ne '582330ED96D4981BC408E6DB5CF2C46033C5E46C43254F229A6AB1EE1711F9EB' -or
    (Get-FileHash -LiteralPath $Pack).Hash -ne '1C9D05FFBC1827E0E6960956A0970C2E4943A57DAA425BFCD937BF9DBF85D08A') {
    throw 'Missing or incompatible conversion tools. Extract the entire 0.53 archive.'
}
$Process = Start-Process -FilePath $Converter -WorkingDirectory $Legacy -WindowStyle Hidden -Wait -PassThru -ArgumentList '--headless --audio-driver Dummy --log-file ../Unity/conversion.log --quit-after 150 -- --convert52'
if ($Process.ExitCode -ne 0 -or !(Test-Path -LiteralPath $Archive) -or (Get-FileHash -LiteralPath $Archive).Hash -ne $Expected) {
    throw 'Game data conversion failed. Check Unity/conversion.log.'
}
Write-Output 'Kisaragi.bin OK'
