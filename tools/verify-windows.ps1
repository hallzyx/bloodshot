# Run on the Windows signing runner before packaging and again after installation.
param(
    [Parameter(Mandatory)][string[]] $Paths,
    [Parameter(Mandatory)][string] $Version,
    [Parameter(Mandatory)][string] $CertificateSha256
)
$ErrorActionPreference = 'Stop'
if ($CertificateSha256 -notmatch '^[0-9a-fA-F]{64}$') { throw 'Missing or malformed certificate pin' }
foreach ($file in $Paths) {
    $info = (Get-Item -LiteralPath $file).VersionInfo
    if (([string]$info.CompanyName).Trim() -ne 'ARROZ TEK' -or ([string]$info.ProductName).Trim() -ne 'Bloodshot' -or
        ([string]$info.ProductVersion).Trim() -notin @($Version, "$Version.0")) {
        throw "Unexpected publisher, product or version on $file"
    }
    $sig = Get-AuthenticodeSignature -LiteralPath $file
    if ($sig.Status -ne 'Valid' -or $sig.SignatureType -ne 'Authenticode' -or
        !$sig.SignerCertificate -or !$sig.TimeStamperCertificate) {
        throw "Missing, invalid or untimestamped Authenticode signature on $file"
    }
    $pin = $sig.SignerCertificate.GetCertHashString([System.Security.Cryptography.HashAlgorithmName]::SHA256)
    if ($pin -ne $CertificateSha256) { throw "Unexpected signing certificate for $file" }
    Write-Host "Verified $file signed by $($sig.SignerCertificate.Subject)"
}
