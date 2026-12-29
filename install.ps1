<#
.SYNOPSIS
  Install Tantrh tools on Windows (x64 and arm64) with SHA-256 and OpenSSH SSHSIG verification.
#>
[CmdletBinding()]
param(
  [ValidateSet('sharbh', 'shulni', 'prangri', 'mandrh', 'gateway', 'hub', 'cagebench', 'all')]
  [string]$Tool = 'sharbh',
  [string]$Tag = '',
  [string]$InstallDir = (Join-Path $env:LOCALAPPDATA 'Tantrh\bin'),
  [switch]$AddToPath,
  [switch]$RequireSig,
  [switch]$NoSigVerify
)

$ErrorActionPreference = 'Stop'

if ($Tool -eq 'all' -and -not [string]::IsNullOrWhiteSpace($Tag)) {
  throw '-Tag cannot be combined with -Tool all.'
}

$archRaw = if ($env:PROCESSOR_ARCHITEW6432) { $env:PROCESSOR_ARCHITEW6432 } else { $env:PROCESSOR_ARCHITECTURE }
switch ($archRaw.ToUpperInvariant()) {
  'ARM64' { $triple = 'aarch64-pc-windows-msvc' }
  'AMD64' { $triple = 'x86_64-pc-windows-msvc' }
  default { throw "Unsupported Windows architecture: $archRaw" }
}

$tmpRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("tantrh-install-" + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $tmpRoot -Force | Out-Null

$signersPath = Join-Path $tmpRoot 'allowed_signers'
@'
# Authorized SSH signing keys for Sharbh release SHA256SUMS.sig verification.
# Verify with: ssh-keygen -Y verify -f .srx/allowed_signers -I sarvex@sharbh -n file -s SHA256SUMS.sig < SHA256SUMS
sarvex@sharbh,sarvex.jatasra@gmail.com namespaces="file,git" ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEho9NXaCEGrhxrVVn6V+h+SkdGWmdD835KFNn+YcHVp
sarvex@sharbh,sarvex@shulni,sarvex@prangri,sarvex@mandrh,sarvex@gateway,sarvex@hub,sarvex@cagebench namespaces="file" ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIO6oLQQzoAkKedvVeYW6dK36F9UdaPZOJvqZ/GTLkWwu
sarvex@sharbh,sarvex.jatasra@gmail.com namespaces="file,git" ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGcKMrbhsbiPIB+ldrxoVjnPuZPPqbSfPUMksLO7VSTk
'@ | Set-Content -LiteralPath $signersPath -Encoding Ascii

function Resolve-LatestTag([string]$repo) {
  $uri = "https://api.github.com/repos/$repo/releases?per_page=10"
  $headers = @{ 'Accept' = 'application/vnd.github+json'; 'User-Agent' = 'tantrh-installer' }
  $releases = Invoke-RestMethod -Uri $uri -Headers $headers
  foreach ($rel in $releases) {
    if (-not $rel.draft -and $rel.tag_name -match '^v[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.-]+)?$') {
      return [string]$rel.tag_name
    }
  }
  throw "Could not resolve latest release tag for $repo."
}

function Expand-ZipArchive([string]$zipPath, [string]$destDir) {
  New-Item -ItemType Directory -Path $destDir -Force | Out-Null
  $bsdtar = Join-Path $env:SystemRoot 'System32\tar.exe'
  if (Test-Path -LiteralPath $bsdtar) {
    & $bsdtar -xf $zipPath -C $destDir
    if ($LASTEXITCODE -eq 0) { return }
  }
  Expand-Archive -LiteralPath $zipPath -DestinationPath $destDir -Force
}

function Install-One([string]$slug, [string]$reqTag) {
  $spec = switch ($slug) {
    'sharbh'    { @{ Repo = 'Tantrh/sharbh';    Stem = 'sharbh-cli'; Principal = 'sarvex@sharbh' } }
    'shulni'    { @{ Repo = 'Tantrh/shulni';    Stem = 'shulni';     Principal = 'sarvex@shulni' } }
    'prangri'   { @{ Repo = 'Tantrh/prangri';   Stem = 'prangri';    Principal = 'sarvex@prangri' } }
    'mandrh'    { @{ Repo = 'Tantrh/mandrh';    Stem = 'mandrh';     Principal = 'sarvex@mandrh' } }
    'gateway'   { @{ Repo = 'Tantrh/gateway';   Stem = 'gateway';    Principal = 'sarvex@gateway' } }
    'hub'       { @{ Repo = 'Tantrh/hub';       Stem = 'hub';        Principal = 'sarvex@hub' } }
    'cagebench' { @{ Repo = 'Tantrh/cagebench'; Stem = 'cagebench';  Principal = 'sarvex@cagebench' } }
  }

  $resolvedTag = if ([string]::IsNullOrWhiteSpace($reqTag)) { Resolve-LatestTag $spec.Repo } else { $reqTag }
  if ($resolvedTag -notmatch '^v(.+?)(?:-r[0-9]+)?$') {
    throw "Invalid release tag: $resolvedTag"
  }
  $ver = $Matches[1]
  $archive = "$($spec.Stem)-v$ver-$triple.zip"
  $baseUrl = "https://github.com/$($spec.Repo)/releases/download/$resolvedTag"

  $work = Join-Path $tmpRoot $slug
  $extract = Join-Path $work 'extract'
  New-Item -ItemType Directory -Path $work -Force | Out-Null
  New-Item -ItemType Directory -Path $InstallDir -Force | Out-Null

  $sumsPath = Join-Path $work 'SHA256SUMS'
  $sigPath = Join-Path $work 'SHA256SUMS.sig'
  $zipPath = Join-Path $work $archive

  Write-Host "==> Downloading $($spec.Repo) $resolvedTag ($archive)"
  Invoke-WebRequest -Uri "$baseUrl/SHA256SUMS" -OutFile $sumsPath -UseBasicParsing
  Invoke-WebRequest -Uri "$baseUrl/SHA256SUMS.sig" -OutFile $sigPath -UseBasicParsing
  Invoke-WebRequest -Uri "$baseUrl/$archive" -OutFile $zipPath -UseBasicParsing

  if (-not $NoSigVerify) {
    $sshKeygen = Get-Command ssh-keygen -ErrorAction SilentlyContinue
    if ($sshKeygen) {
      $rawSums = Get-Content -LiteralPath $sumsPath -Raw
      $rawSums | & $sshKeygen.Source -Y verify -f $signersPath -I $spec.Principal -n file -s $sigPath | Out-Null
      if ($LASTEXITCODE -ne 0) {
        throw "SSHSIG verification failed for $($spec.Principal)."
      }
      Write-Host "    Verified SSHSIG for $($spec.Principal)"
    } elseif ($RequireSig) {
      throw 'ssh-keygen not found and -RequireSig was set.'
    } else {
      Write-Warning 'ssh-keygen not found; skipping SSHSIG verification (SHA-256 still enforced).'
    }
  }

  $expected = $null
  foreach ($line in Get-Content -LiteralPath $sumsPath) {
    if ($line -match '^([0-9a-fA-F]{64})\s+\*?(.+)$' -and $Matches[2].Trim() -eq $archive) {
      $expected = $Matches[1].ToLowerInvariant()
      break
    }
  }
  if (-not $expected) {
    throw "Archive '$archive' not listed in SHA256SUMS."
  }
  $actual = (Get-FileHash -LiteralPath $zipPath -Algorithm SHA256).Hash.ToLowerInvariant()
  if ($expected -ne $actual) {
    throw "SHA-256 mismatch for $archive (expected $expected, got $actual)."
  }
  Write-Host "    Verified SHA-256 ($actual)"

  Expand-ZipArchive -zipPath $zipPath -destDir $extract
  $prefix = Split-Path -Parent $InstallDir

  switch ($slug) {
    'sharbh' {
      Get-ChildItem -LiteralPath $extract -Filter '*.exe' -File | Copy-Item -Destination $InstallDir -Force
    }
    'shulni' {
      foreach ($exe in @('srx-sn.exe', 'sn-lsp.exe', 'sn-bridge.exe', 'sn-reg.exe')) {
        Copy-Item -LiteralPath (Join-Path $extract $exe) -Destination (Join-Path $InstallDir $exe) -Force
      }
    }
    'prangri' {
      foreach ($exe in @('srx-sbc.exe', 'srx-gui.exe')) {
        Copy-Item -LiteralPath (Join-Path $extract $exe) -Destination (Join-Path $InstallDir $exe) -Force
      }
    }
    'mandrh' {
      Copy-Item -LiteralPath (Join-Path $extract 'bin\mn.exe') -Destination (Join-Path $InstallDir 'mn.exe') -Force
    }
    'gateway' {
      Copy-Item -LiteralPath (Join-Path $extract 'bin\srx-gateway.exe') -Destination (Join-Path $InstallDir 'srx-gateway.exe') -Force
    }
    'hub' {
      Copy-Item -LiteralPath (Join-Path $extract 'bin\srx-hub.exe') -Destination (Join-Path $InstallDir 'srx-hub.exe') -Force
    }
    'cagebench' {
      Copy-Item -LiteralPath (Join-Path $extract 'bin\cagebench.exe') -Destination (Join-Path $InstallDir 'cagebench.exe') -Force
      $shareDir = Join-Path $prefix 'share\cagebench'
      New-Item -ItemType Directory -Path $shareDir -Force | Out-Null
      foreach ($d in @('adapters', 'tasks', 'disputes', 'paper')) {
        $src = Join-Path $extract $d
        if (Test-Path -LiteralPath $src) {
          Copy-Item -LiteralPath $src -Destination $shareDir -Recurse -Force
        }
      }
    }
  }

  Write-Host "    Installed $slug ($resolvedTag) into $InstallDir"
}

try {
  if ($Tool -eq 'all') {
    foreach ($item in @('sharbh', 'shulni', 'prangri', 'mandrh', 'gateway', 'hub', 'cagebench')) {
      Install-One $item ''
    }
  } else {
    Install-One $Tool $Tag
  }

  if ($AddToPath) {
    $userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
    if (-not $userPath -or ($userPath -split ';') -notcontains $InstallDir) {
      $newPath = if ($userPath) { "$userPath;$InstallDir" } else { $InstallDir }
      [Environment]::SetEnvironmentVariable('Path', $newPath, 'User')
      Write-Host "    Added $InstallDir to user PATH."
    }
  }
} finally {
  if (Test-Path -LiteralPath $tmpRoot) {
    Remove-Item -LiteralPath $tmpRoot -Recurse -Force -ErrorAction SilentlyContinue
  }
}
