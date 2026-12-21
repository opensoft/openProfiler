# Run from code/ in a job without signing privileges.
[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidateSet('export','embed')][string]$Phase,
    [Parameter(Mandatory)][string]$Directory,
    [string]$UninstallerSha256
)
$ErrorActionPreference = 'Stop'
$env:OP_NSIS_UNINSTALLER = Join-Path (Resolve-Path -LiteralPath $Directory).Path 'uninstall.exe'
$env:OP_NSIS_PHASE = $Phase
$env:OP_NSIS_UNINSTALLER_SHA256 = $UninstallerSha256
$env:OP_NSIS_PWSH = Join-Path $PSHOME 'pwsh.exe'
$env:OP_NSIS_FINALIZER = Join-Path $PSScriptRoot 'nsis-finalize.ps1'
$hooks = Join-Path $PSScriptRoot 'nsis-uninstaller.nsh'
$config = @{bundle = @{windows = @{nsis = @{installerHooks = $hooks}}}}
$path = Join-Path $env:RUNNER_TEMP "openprofiler-$Phase.json"
$config | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $path -Encoding utf8
pnpm tauri bundle --bundles nsis --config $path
if ($LASTEXITCODE) { throw "NSIS $Phase failed" }
if ($Phase -eq 'export') {
    $file = Get-Item -LiteralPath $env:OP_NSIS_UNINSTALLER
    if ($file.PSIsContainer -or $file.LinkType -or !$file.Length -or
        (Get-AuthenticodeSignature -LiteralPath $file.FullName).Status -ne 'NotSigned') {
        throw 'Expected one unsigned NSIS uninstaller'
    }
}
