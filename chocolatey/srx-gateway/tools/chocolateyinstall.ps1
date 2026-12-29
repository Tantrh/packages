$ErrorActionPreference = 'Stop'
$toolsDir = "$(Split-Path -parent $MyInvocation.MyCommand.Definition)"
if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') {
  $url = 'https://github.com/Tantrh/gateway/releases/download/v0.0.1/gateway-v0.0.1-aarch64-pc-windows-msvc.zip'
  $checksum = '9A89B1D9672CD75A89F1132B31B5EAE4751717C01504150A3E2E008D674E9BA6'
} else {
  $url = 'https://github.com/Tantrh/gateway/releases/download/v0.0.1/gateway-v0.0.1-x86_64-pc-windows-msvc.zip'
  $checksum = 'C2FC465B34FDB0A6053312643852DA591EA6390FE0C8CCEE8AAD6D5E4F2D3DFD'
}
Install-ChocolateyZipPackage -PackageName 'srx-gateway' -Url64bit $url -Checksum64 $checksum -ChecksumType64 'sha256' -UnzipLocation $toolsDir
