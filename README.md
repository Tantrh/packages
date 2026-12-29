# Tantrh Packages

* **Author:** Sarvex Jatasra (`@sarvex`)
* **Status:** Active
* **Standard:** ASD-STE100 Issue 9

This repository hosts unified Nix flake packages, WinGet manifests, AUR recipes, Chocolatey packages, and signed installers for all seven Tantrh repositories: [Sharbh](https://github.com/Tantrh/sharbh), [Shulni](https://github.com/Tantrh/shulni), [Prangri](https://github.com/Tantrh/prangri), [Mandrh](https://github.com/Tantrh/mandrh), [Gateway](https://github.com/Tantrh/gateway), [Hub](https://github.com/Tantrh/hub), and [CageBench](https://github.com/Tantrh/cagebench).

## Nix Flake

Run any tool without global installation:

```sh
nix run github:Tantrh/packages#sharbh -- --version
nix run github:Tantrh/packages#shulni -- --help
nix run github:Tantrh/packages#prangri -- --version
nix run github:Tantrh/packages#mandrh -- --version
nix run github:Tantrh/packages#srx-gateway -- --version
nix run github:Tantrh/packages#srx-hub -- --version
nix run github:Tantrh/packages#cagebench -- --version
```

## One-Line Installers

POSIX (`macOS` and `Linux`, verifies SHA-256 and OpenSSH `SSHSIG`):

```sh
curl -fsSL https://sharbh.dev/install.sh | sh -s -- --tool sharbh
```

Mirror URL:

```sh
curl -fsSL https://raw.githubusercontent.com/Tantrh/packages/main/install.sh | sh -s -- --tool sharbh
```

Windows PowerShell (`5.1+` and `7+`, verifies SHA-256 and OpenSSH `SSHSIG`):

```powershell
iwr -useb https://sharbh.dev/install.ps1 | iex
```

Mirror URL:

```powershell
iwr -useb https://raw.githubusercontent.com/Tantrh/packages/main/install.ps1 | iex
```

Pass `--tool all` to install every tool in one command.

## All `0.0.1` Distribution Channels

| Channel | Source |
| :--- | :--- |
| Homebrew (`macOS` and `Linux`) | [`Tantrh/homebrew-tap`](https://github.com/Tantrh/homebrew-tap) |
| Scoop (`Windows`) | [`Tantrh/scoop-bucket`](https://github.com/Tantrh/scoop-bucket) |
| Container images (`OCI`, multi-arch) | `ghcr.io/tantrh/<repo>:0.0.1` |
| Nix Flake | `flake.nix`, `nix/<pkg>.nix` |
| WinGet (`v1.6.0` singleton) | `winget/manifests/t/Tantrh/<Name>/<version>/` |
| AUR (`-bin`) | `aur/<pkg>-bin/{PKGBUILD,.SRCINFO}` |
| Chocolatey | `chocolatey/<pkg>/{<pkg>.nuspec,tools/chocolateyinstall.ps1}` |

## Maintainer Sync

Run the pure-Rust sync command from `Tantrh/sharbh`:

```sh
cargo xtask release publish-manifests --repo all
```

## License

Apache-2.0. See [LICENSE](LICENSE) and [NOTICE](NOTICE).
