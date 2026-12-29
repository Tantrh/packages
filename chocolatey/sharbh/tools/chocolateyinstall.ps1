$ErrorActionPreference = 'Stop'
$toolsDir = "$(Split-Path -parent $MyInvocation.MyCommand.Definition)"
if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') {
  $url = 'https://github.com/Tantrh/sharbh/releases/download/v0.0.1-r6/sharbh-cli-v0.0.1-aarch64-pc-windows-msvc.zip'
  $checksum = 'FCE0894D0595523AF9865C791609AEE435196657CACF08A5DECAACDB3E896FFD'
} else {
  $url = 'https://github.com/Tantrh/sharbh/releases/download/v0.0.1-r6/sharbh-cli-v0.0.1-x86_64-pc-windows-msvc.zip'
  $checksum = 'DD146F424CF8CC71C111024BC9691895FBF24E97B50E669386EDE318EBDAD9E8'
}
Install-ChocolateyZipPackage -PackageName 'sharbh' -Url64bit $url -Checksum64 $checksum -ChecksumType64 'sha256' -UnzipLocation $toolsDir
