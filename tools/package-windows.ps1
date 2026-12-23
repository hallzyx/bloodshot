param([Parameter(Mandatory)][string] $Version)
$ErrorActionPreference = 'Stop'
$files = @('Bloodshot.exe', 'BloodshotCamera.dll')
& ./tools/verify-windows.ps1 -Paths ($files | ForEach-Object { "signed-app/$_" }) -Version $Version -CertificateSha256 $env:SIGNPATH_CERT_SHA256
foreach ($name in $files) { Copy-Item -LiteralPath "signed-app/$name" -Destination "dist/$name" -Force }
$setup = Join-Path $env:RUNNER_TEMP 'inno.exe'
$dir = Join-Path $env:RUNNER_TEMP 'Inno'
Invoke-WebRequest 'https://github.com/jrsoftware/issrc/releases/download/is-7_1_1/innosetup-7.1.1-x64.exe' -OutFile $setup
if ((Get-FileHash $setup).Hash -ne '8a5a6711c3766a6e5fb74f280ba0e3551e719ce94538d901fdbd1f8f9920b3f0') {
    throw 'Inno Setup checksum mismatch'
}
$proc = Start-Process $setup -ArgumentList '/VERYSILENT','/SUPPRESSMSGBOXES','/NORESTART','/CURRENTUSER',"/DIR=`"$dir`"" -Wait -PassThru
if ($proc.ExitCode -ne 0) { throw 'Failed to install Inno Setup' }
& "$dir/ISCC.exe" windows/setup.iss
if ($LASTEXITCODE -ne 0) { throw 'Installer compilation failed' }
