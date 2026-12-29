$ErrorActionPreference = 'Stop'
$toolsDir = "$(Split-Path -parent $MyInvocation.MyCommand.Definition)"
if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') {
  $url = 'https://github.com/Tantrh/shulni/releases/download/v0.0.1/shulni-v0.0.1-aarch64-pc-windows-msvc.zip'
  $checksum = '30AE885A9278B71B8433F274CA5D443603D510897D84231B8DF538699236701C'
} else {
  $url = 'https://github.com/Tantrh/shulni/releases/download/v0.0.1/shulni-v0.0.1-x86_64-pc-windows-msvc.zip'
  $checksum = '1D52041AC5F86141426B75076D37DCD4878156E99CE802CA0655B8A9EF894E36'
}
Install-ChocolateyZipPackage -PackageName 'shulni' -Url64bit $url -Checksum64 $checksum -ChecksumType64 'sha256' -UnzipLocation $toolsDir
