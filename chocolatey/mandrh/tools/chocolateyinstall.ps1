$ErrorActionPreference = 'Stop'
$toolsDir = "$(Split-Path -parent $MyInvocation.MyCommand.Definition)"
if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') {
  $url = 'https://github.com/Tantrh/mandrh/releases/download/v0.0.1-r1/mandrh-v0.0.1-aarch64-pc-windows-msvc.zip'
  $checksum = '11E188C788D0F70AC9BED9E05A888FE87AF80A2D40884E900E1649B695D34535'
} else {
  $url = 'https://github.com/Tantrh/mandrh/releases/download/v0.0.1-r1/mandrh-v0.0.1-x86_64-pc-windows-msvc.zip'
  $checksum = 'A4CB115CF2B190F4DBD5D3EF668ADF9D43E9A80B6122D3CA2223322554AA6071'
}
Install-ChocolateyZipPackage -PackageName 'mandrh' -Url64bit $url -Checksum64 $checksum -ChecksumType64 'sha256' -UnzipLocation $toolsDir
