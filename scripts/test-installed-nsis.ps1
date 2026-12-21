# Exercise the final signed installer only on a fresh, unprivileged Actions runner.
[CmdletBinding()]
param([Parameter(Mandatory)][string]$Directory)
$ErrorActionPreference = 'Stop'
if ($env:GITHUB_ACTIONS -ne 'true' -or $env:OP_RUNNER_ENVIRONMENT -ne 'github-hosted') {
    throw 'Requires a disposable GitHub-hosted runner'
}
$folder = Join-Path $env:LOCALAPPDATA 'openProfiler'
if (Test-Path -LiteralPath $folder) { throw 'Expected a clean installation target' }
$receipt = Get-Content -LiteralPath (Join-Path $Directory installer-receipt.json) -Raw | ConvertFrom-Json
$installer = @($receipt.installers | Where-Object file -like '*-setup.exe')
if ($installer.Count -ne 1) { throw 'Expected a single NSIS installer' }
$setup = Join-Path $Directory $installer[0].file
$remove = Join-Path $folder 'uninstall.exe'
function Confirm-InstalledBinary([string]$File, [string]$Expected) {
    $sig = Get-AuthenticodeSignature -LiteralPath $File
    if ($Expected -notmatch '^[a-f0-9]{64}$' -or
        (Get-FileHash -LiteralPath $File).Hash -ne $Expected -or $sig.Status -ne 'Valid' -or
        !$sig.TimeStamperCertificate -or $sig.SignerCertificate.Subject -notmatch '(^|,\s*)O=Opensoft Inc(,|$)') {
        throw "Signature, timestamp, publisher or hash mismatch for $File"
    }
}
function Invoke-SilentSetup([string]$File) {
    $p = Start-Process -FilePath $File -ArgumentList '/S' -PassThru -Wait -WindowStyle Hidden
    if ($p.ExitCode -ne 0) { throw "Installer returned $($p.ExitCode)" }
}
Confirm-InstalledBinary $setup $installer[0].sha256
Invoke-SilentSetup $setup
$app = Join-Path $folder 'opensoft-open-profiler.exe'
Confirm-InstalledBinary $app $installer[0].payload_sha256
Confirm-InstalledBinary $remove $receipt.nsis_uninstaller_sha256
Invoke-SilentSetup $remove
if ((Test-Path -LiteralPath $app) -or (Test-Path -LiteralPath $remove)) {
    throw 'Uninstall left the application or uninstaller in place'
}
