param([string]$Root = (Join-Path $PSScriptRoot 'Assets\StreamingAssets'))
$ErrorActionPreference = 'Stop'
function Read-BankDigest([string]$File) {
    $Stream = [IO.File]::OpenRead($File)
    try {
        $Algorithm = [Security.Cryptography.SHA256]::Create()
        try { return [BitConverter]::ToString($Algorithm.ComputeHash($Stream)).Replace('-','') }
        finally { $Algorithm.Dispose() }
    } finally { $Stream.Dispose() }
}
$Expected = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'Banks.sha256')
foreach($Entry in $Expected) {
    $Hash, $Relative = $Entry -split '  ', 2
    $Path = Join-Path $Root $Relative
    if (!(Test-Path -LiteralPath $Path -PathType Leaf) -or (Read-BankDigest $Path) -ne $Hash) {
        throw "Missing or damaged content: $Relative"
    }
}
if ((Get-ChildItem -LiteralPath (Join-Path $Root 'Kisaragi') -Filter '*.bytes' -File).Count -ne ($Expected.Count - 1)) {
    throw 'Unexpected bank parts. Extract the project to an empty folder.'
}
Write-Output "Verified $($Expected.Count) Unity content files."
