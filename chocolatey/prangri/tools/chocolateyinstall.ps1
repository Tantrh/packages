$ErrorActionPreference = 'Stop'
$toolsDir = "$(Split-Path -parent $MyInvocation.MyCommand.Definition)"
if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') {
  $url = 'https://github.com/Tantrh/prangri/releases/download/v0.0.1-r3/prangri-v0.0.1-aarch64-pc-windows-msvc.zip'
  $checksum = 'EFD1B22E320A29E5B32FC310B2783AAF21CC1FF870CD543617375FC9C2CD9881'
} else {
  $url = 'https://github.com/Tantrh/prangri/releases/download/v0.0.1-r3/prangri-v0.0.1-x86_64-pc-windows-msvc.zip'
  $checksum = '7955630B319C48089CCA575B1C4E20523538799A42EB42A678A0BE9F1C4BA3E2'
}
Install-ChocolateyZipPackage -PackageName 'prangri' -Url64bit $url -Checksum64 $checksum -ChecksumType64 'sha256' -UnzipLocation $toolsDir
