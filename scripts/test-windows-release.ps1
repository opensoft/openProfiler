# Offline unit tests. The signature double is local to this test process.
$ErrorActionPreference = 'Stop'
$verifier = Join-Path $PSScriptRoot 'verify-windows-release.ps1'
$dir = New-Item -ItemType Directory -Path (Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString()))
$path = Join-Path $dir.FullName 'installer-receipt.json'
$signature = [pscustomobject]@{
    Status = 'Valid'
    TimeStamperCertificate = 'test timestamp'
    SignerCertificate = [pscustomobject]@{ Subject = 'O=Opensoft Inc,C=US'; Thumbprint = 'test publisher' }
}
function Get-AuthenticodeSignature([string] $LiteralPath) {
    if (!(Test-Path -LiteralPath $LiteralPath -PathType Leaf)) { throw 'missing fixture' }
    return $signature
}
function Assert-Rejected([string] $case) {
    try { & $verifier @params } catch { return }
    throw "Unexpectedly accepted $case"
}
try {
    $assets = foreach ($name in 'openProfiler_0.2.0_x64.msi', 'openProfiler_0.2.0_x64-setup.exe') {
        $file = Join-Path $dir.FullName $name
        Set-Content -LiteralPath $file -Value $name
        @{ file = $name; sha256 = (Get-FileHash $file).Hash; payload_sha256 = 'a' * 64; signer_thumbprint = 'test publisher' }
    }
    $record = @{ version = '0.2.0'; revision = 'a' * 40; run_id = '12'; run_attempt = '2'; installers = $assets }
    $record | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $path
    $params = @{
        Directory = $dir.FullName
        ReceiptSha256 = (Get-FileHash $path).Hash
        Revision = $record.revision
        RunId = '12'
        Attempt = '2'
        Version = '0.2.0'
    }
    & $verifier @params
    foreach ($case in @{RunId='13';Attempt='1';Version='0.2.1';Revision='b'*40;ReceiptSha256='b'*64}.GetEnumerator()) {
        $old = $params[$case.Key]
        $params[$case.Key] = $case.Value
        Assert-Rejected $case.Key
        $params[$case.Key] = $old
    }
    $signature.SignerCertificate.Subject = 'O=Unrelated Publisher'
    Assert-Rejected 'publisher'
    $signature.SignerCertificate.Subject = 'O=Opensoft Inc'
    $signature.TimeStamperCertificate = $null
    Assert-Rejected 'missing timestamp'
    $signature.TimeStamperCertificate = 'test timestamp'
    $signature.Status = 'NotSigned'
    Assert-Rejected 'unsigned'
    $signature.Status = 'Valid'
    $signature.SignerCertificate.Thumbprint = 'another certificate'
    Assert-Rejected 'certificate'
    $signature.SignerCertificate.Thumbprint = 'test publisher'
    & $verifier @params
    $record.installers = @($assets[0],$assets[0])
    $record | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $path
    $params.ReceiptSha256 = (Get-FileHash $path).Hash
    Assert-Rejected 'duplicate asset'
    $record.installers = $assets
    $record | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $path
    $params.ReceiptSha256 = (Get-FileHash $path).Hash
    Add-Content -LiteralPath (Join-Path $dir.FullName $assets[1].file) -Value 'tampered'
    Assert-Rejected 'tampered installer'
    Write-Output 'Installer verification tests passed'
} finally {
    Get-ChildItem -LiteralPath $dir.FullName -File | ForEach-Object { Remove-Item -LiteralPath $_.FullName }
    Remove-Item -LiteralPath $dir.FullName
}
