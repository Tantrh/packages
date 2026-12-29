$ErrorActionPreference = 'Stop'
$toolsDir = "$(Split-Path -parent $MyInvocation.MyCommand.Definition)"
if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') {
  $url = 'https://github.com/Tantrh/hub/releases/download/v0.0.1-r2/hub-v0.0.1-aarch64-pc-windows-msvc.zip'
  $checksum = '9F9AE1B1F4FEC098E54732299ACEDD4950E73B77D2ED2D1E96DC1F42CDA802C0'
} else {
  $url = 'https://github.com/Tantrh/hub/releases/download/v0.0.1-r2/hub-v0.0.1-x86_64-pc-windows-msvc.zip'
  $checksum = '81B1FEAAD1A69A48010B96A57BFEF326814273443192D0E7363F19FB73BEAA97'
}
Install-ChocolateyZipPackage -PackageName 'srx-hub' -Url64bit $url -Checksum64 $checksum -ChecksumType64 'sha256' -UnzipLocation $toolsDir
