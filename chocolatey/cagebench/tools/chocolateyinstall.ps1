$ErrorActionPreference = 'Stop'
$toolsDir = "$(Split-Path -parent $MyInvocation.MyCommand.Definition)"
if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') {
  $url = 'https://github.com/Tantrh/cagebench/releases/download/v0.0.1-r3/cagebench-v0.0.1-aarch64-pc-windows-msvc.zip'
  $checksum = '6E305E3154589D3324CD52A674B05BC33A81FF7C59472DB7DB715FC170212FCD'
} else {
  $url = 'https://github.com/Tantrh/cagebench/releases/download/v0.0.1-r3/cagebench-v0.0.1-x86_64-pc-windows-msvc.zip'
  $checksum = '98FB28DF64883E96FB2BDFAFFD6EF455A1DE01C4FD1A6A82D615ABA8FAD0601B'
}
Install-ChocolateyZipPackage -PackageName 'cagebench' -Url64bit $url -Checksum64 $checksum -ChecksumType64 'sha256' -UnzipLocation $toolsDir
