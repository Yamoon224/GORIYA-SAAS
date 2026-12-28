# Signe l'application compilée puis génère l'installateur signé.
# Prérequis : flutter build windows --release
# Le certificat "CN=Goriya" doit être présent dans Cert:\CurrentUser\My.
param(
  [string]$TimestampUrl = 'http://timestamp.digicert.com'
)
$ErrorActionPreference = 'Stop'

$cert = Get-ChildItem Cert:\CurrentUser\My -CodeSigningCert |
  Where-Object { $_.Subject -like 'CN=Goriya*' -and $_.NotAfter -gt (Get-Date) } |
  Sort-Object NotAfter -Descending | Select-Object -First 1
if (-not $cert) { throw 'Certificat de signature "CN=Goriya" introuvable.' }

$signtool = Get-ChildItem "${env:ProgramFiles(x86)}\Windows Kits\10\bin\*\x64\signtool.exe" |
  Select-Object -Last 1 -ExpandProperty FullName
$iscc = "$env:LOCALAPPDATA\Programs\Inno Setup 6\ISCC.exe"
$release = Join-Path $PSScriptRoot '..\build\windows\x64\runner\Release'

$binaries = @("$release\entreprise_desktop.exe", "$release\flutter_inappwebview_windows_plugin.dll", "$release\flutter_windows.dll")
& $signtool sign /sha1 $cert.Thumbprint /fd SHA256 /tr $TimestampUrl /td SHA256 $binaries
if ($LASTEXITCODE -ne 0) { throw 'Échec de la signature des binaires.' }

# Dans la commande Inno Setup, $q vaut un guillemet et $f le fichier à signer
$command = '$q' + $signtool + '$q sign /sha1 ' + $cert.Thumbprint + ' /fd SHA256 /tr ' + $TimestampUrl + ' /td SHA256 $f'
& $iscc "/Sgoriya=$command" /DSign (Join-Path $PSScriptRoot 'goriya_saas.iss')
if ($LASTEXITCODE -ne 0) { throw "Échec de la génération de l'installateur." }
