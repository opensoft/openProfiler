# Called by makensis on a packaging runner. Never run this on the signing runner.
[CmdletBinding()]
param([Parameter(Mandatory)][string]$Generated)
$ErrorActionPreference = 'Stop'
$target = Get-Item -LiteralPath $Generated -Force
if ($target.PSIsContainer -or $target.LinkType -or !$target.Length) {
    throw 'Expected the regular uninstaller file from NSIS'
}
$file = $env:OP_NSIS_UNINSTALLER
if (![IO.Path]::IsPathFullyQualified($file) -or [IO.Path]::GetFileName($file) -cne 'uninstall.exe') {
    throw 'Missing uninstaller transfer path'
}
switch -CaseSensitive ($env:OP_NSIS_PHASE) {
    'export' {
        [IO.File]::Copy($target.FullName, $file, $false)
    }
    'embed' {
        $expected = $env:OP_NSIS_UNINSTALLER_SHA256
        $inputFile = Get-Item -LiteralPath $file -Force
        if ($inputFile.PSIsContainer -or $inputFile.LinkType -or
            $expected -notmatch '^[a-f0-9]{64}$' -or (Get-FileHash -LiteralPath $file).Hash -ne $expected) {
            throw 'Expected the signed uninstaller from this signing run'
        }
        $sig = Get-AuthenticodeSignature -LiteralPath $file
        if ($sig.Status -ne 'Valid' -or !$sig.TimeStamperCertificate -or
            $sig.SignerCertificate.Subject -notmatch '(^|,\s*)O=Opensoft Inc(,|$)') {
            throw 'Expected a trusted timestamped Opensoft uninstaller'
        }
        [IO.File]::Copy($file, $target.FullName, $true)
        if ((Get-FileHash -LiteralPath $target.FullName).Hash -ne $expected) {
            throw 'NSIS received different uninstaller bytes'
        }
    }
    default { throw 'Unknown uninstaller packaging phase' }
}
