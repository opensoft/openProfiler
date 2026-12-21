[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Directory,
    [Parameter(Mandatory)][ValidatePattern('^[0-9a-fA-F]{64}$')][string]$ReceiptSha256,
    [Parameter(Mandatory)][ValidatePattern('^[0-9a-f]{40}$')][string]$Revision,
    [Parameter(Mandatory)][ValidatePattern('^[1-9][0-9]*$')][string]$RunId,
    [Parameter(Mandatory)][ValidatePattern('^[1-9][0-9]*$')][string]$Attempt,
    [Parameter(Mandatory)][ValidatePattern('^[0-9]+\.[0-9]+\.[0-9]+$')][string]$Version
)
$ErrorActionPreference = 'Stop'
$expected = @("openProfiler_${Version}_x64-setup.exe", "openProfiler_${Version}_x64.msi")
$files = @(Get-ChildItem -LiteralPath $Directory -Force)
if ($files.Count -ne 3 -or @($files | Where-Object { $_.PSIsContainer -or $_.LinkType }).Count) {
    throw 'Expected two regular installers and one receipt'
}
$path = Join-Path $Directory 'installer-receipt.json'
if ((Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash -ne $ReceiptSha256) {
    throw 'Receipt differs from the approved acceptance record'
}
$receipt = Get-Content -LiteralPath $path -Raw | ConvertFrom-Json
if ($receipt.version -cne $Version -or $receipt.revision -cne $Revision -or
    $receipt.run_id -ne $RunId -or $receipt.run_attempt -ne $Attempt -or
    $receipt.nsis_uninstaller_sha256 -isnot [string] -or
    $receipt.nsis_uninstaller_sha256 -notmatch '^[a-f0-9]{64}$' -or
    @($receipt.installers).Count -ne 2) {
    throw 'Receipt does not identify this version, commit and signing attempt'
}
foreach ($name in $expected) {
    $rows = @($receipt.installers | Where-Object file -CEQ $name)
    $file = Join-Path $Directory $name
    if ($rows.Count -ne 1 -or $rows[0].payload_sha256 -notmatch '^[0-9a-f]{64}$' -or
        (Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -ne $rows[0].sha256) {
        throw "Installer or payload digest missing or mismatched for $name"
    }
    $sig = Get-AuthenticodeSignature -LiteralPath $file
    if ($sig.Status -ne 'Valid' -or !$sig.TimeStamperCertificate -or
        $sig.SignerCertificate.Subject -notmatch '(^|,\s*)O=Opensoft Inc(,|$)' -or
        $sig.SignerCertificate.Thumbprint -ne $rows[0].signer_thumbprint) {
        throw "Untrusted publisher or timestamp for $name"
    }
}
