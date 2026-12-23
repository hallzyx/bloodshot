param([Parameter(Mandatory)][string] $Version)
$ErrorActionPreference = 'Stop'
$exe = "Bloodshot-Setup-$Version-x64.exe"
$setup = (Resolve-Path -LiteralPath "signed-setup/$exe").Path
& ./tools/verify-windows.ps1 -Paths $setup -Version $Version -CertificateSha256 $env:SIGNPATH_CERT_SHA256
$proc = Start-Process $setup -ArgumentList '/VERYSILENT','/SUPPRESSMSGBOXES','/NORESTART' -Wait -PassThru
if ($proc.ExitCode -ne 0) { throw "Installation failed ($($proc.ExitCode))" }
$installed = Join-Path $env:LOCALAPPDATA 'Programs/Bloodshot'
if ((Get-FileHash (Join-Path $installed 'LICENSE')).Hash -ne (Get-FileHash 'LICENSE').Hash) {
    throw 'The installed license differs from the repository license'
}
foreach ($name in @('Bloodshot.exe', 'BloodshotCamera.dll')) {
    $path = Join-Path $installed $name
    & ./tools/verify-windows.ps1 -Paths $path -Version $Version -CertificateSha256 $env:SIGNPATH_CERT_SHA256
    if ((Get-FileHash $path).Hash -ne (Get-FileHash "signed-app/$name").Hash) {
        throw "Installed file differs from verified input $name"
    }
}
$hash = (Get-FileHash $setup).Hash.ToLowerInvariant()
[IO.File]::WriteAllText("$setup.sha256", "$hash  $exe`n", [Text.Encoding]::ASCII)
