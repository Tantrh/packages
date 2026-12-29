#!/bin/sh
set -eu

TOOL="sharbh"
TAG=""
INSTALL_DIR="${TANTRH_INSTALL_DIR:-$HOME/.local/bin}"
REQUIRE_SIG=0
VERIFY_SIG=1

usage() {
  cat <<'EOF'
Usage: install.sh [--tool <name|all>] [--tag <v...>] [--dir <path>] [--require-sig] [--no-sig-verify]

Tools:
  sharbh     Sharbh ADE CLI and TUI (default)
  shulni     Shulni compiler, LSP, and C11 bridge
  prangri    Prangri GUI toolkit, SBC renderer, and C11 headers
  mandrh     Mandrh agentic OS lifecycle CLI
  gateway    Sharbh Gateway blind-streaming inference router
  hub        Sharbh Hub TUF/DSSE catalog tool
  cagebench  CageBench ADE confinement benchmark
  all        Install all seven Tantrh tools

Options:
  --tag <v...>     Install an explicit release tag (default: latest non-draft release)
  --dir <path>     Install binaries into <path> (default: ~/.local/bin)
  --require-sig    Fail if ssh-keygen is missing for SSHSIG verification
  --no-sig-verify  Skip OpenSSH SSHSIG verification (SHA-256 is always verified)
  -h, --help       Show this help text
EOF
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --tool)
      [ "$#" -ge 2 ] || { echo "ERROR: Missing value for --tool" >&2; exit 1; }
      TOOL="$2"
      shift 2
      ;;
    --tag)
      [ "$#" -ge 2 ] || { echo "ERROR: Missing value for --tag" >&2; exit 1; }
      TAG="$2"
      shift 2
      ;;
    --dir)
      [ "$#" -ge 2 ] || { echo "ERROR: Missing value for --dir" >&2; exit 1; }
      INSTALL_DIR="$2"
      shift 2
      ;;
    --require-sig)
      REQUIRE_SIG=1
      shift
      ;;
    --no-sig-verify)
      VERIFY_SIG=0
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "ERROR: Unknown argument: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

case "$TOOL" in
  sharbh|shulni|prangri|mandrh|gateway|hub|cagebench|all) ;;
  *)
    echo "ERROR: Unsupported tool '$TOOL'." >&2
    exit 1
    ;;
esac

if [ "$TOOL" = "all" ] && [ -n "$TAG" ]; then
  echo "ERROR: --tag cannot be combined with --tool all." >&2
  exit 1
fi

need_cmd() {
  command -v "$1" >/dev/null 2>&1 || { echo "ERROR: Required command '$1' not found." >&2; exit 1; }
}

need_cmd curl
need_cmd tar
need_cmd uname

OS="$(uname -s)"
ARCH="$(uname -m)"
case "$OS" in
  Darwin) OS_PART="apple-darwin" ;;
  Linux)  OS_PART="unknown-linux-gnu" ;;
  *)
    echo "ERROR: Unsupported OS '$OS'." >&2
    exit 1
    ;;
esac
case "$ARCH" in
  arm64|aarch64) ARCH_PART="aarch64" ;;
  x86_64|amd64)  ARCH_PART="x86_64" ;;
  *)
    echo "ERROR: Unsupported architecture '$ARCH'." >&2
    exit 1
    ;;
esac
TRIPLE="${ARCH_PART}-${OS_PART}"

sha256_of() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" | awk '{print $1}'
  elif command -v shasum >/dev/null 2>&1; then
    shasum -a 256 "$1" | awk '{print $1}'
  else
    echo "ERROR: Neither sha256sum nor shasum found." >&2
    exit 1
  fi
}

TMP_ROOT="$(mktemp -d)"
trap 'rm -rf "$TMP_ROOT"' EXIT

SIGNERS_FILE="$TMP_ROOT/allowed_signers"
cat <<'EOF' > "$SIGNERS_FILE"
# Authorized SSH signing keys for Sharbh release SHA256SUMS.sig verification.
# Verify with: ssh-keygen -Y verify -f .srx/allowed_signers -I sarvex@sharbh -n file -s SHA256SUMS.sig < SHA256SUMS
sarvex@sharbh,sarvex.jatasra@gmail.com namespaces="file,git" ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEho9NXaCEGrhxrVVn6V+h+SkdGWmdD835KFNn+YcHVp
sarvex@sharbh,sarvex@shulni,sarvex@prangri,sarvex@mandrh,sarvex@gateway,sarvex@hub,sarvex@cagebench namespaces="file" ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIO6oLQQzoAkKedvVeYW6dK36F9UdaPZOJvqZ/GTLkWwu
sarvex@sharbh,sarvex.jatasra@gmail.com namespaces="file,git" ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGcKMrbhsbiPIB+ldrxoVjnPuZPPqbSfPUMksLO7VSTk
EOF

resolve_latest_tag() {
  repo="$1"
  api_url="https://api.github.com/repos/${repo}/releases?per_page=10"
  json="$(curl -fsSL -H "Accept: application/vnd.github+json" "$api_url")"
  found="$(printf '%s\n' "$json" | tr ',' '\n' | sed -n 's/.*"tag_name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | grep -E '^v[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.-]+)?$' | head -n 1 || true)"
  if [ -z "$found" ]; then
    echo "ERROR: Could not resolve latest release tag for ${repo}." >&2
    exit 1
  fi
  printf '%s' "$found"
}

install_one() {
  slug="$1"
  req_tag="$2"
  case "$slug" in
    sharbh)    repo="Tantrh/sharbh";    stem="sharbh-cli"; principal="sarvex@sharbh" ;;
    shulni)    repo="Tantrh/shulni";    stem="shulni";     principal="sarvex@shulni" ;;
    prangri)   repo="Tantrh/prangri";   stem="prangri";    principal="sarvex@prangri" ;;
    mandrh)    repo="Tantrh/mandrh";    stem="mandrh";     principal="sarvex@mandrh" ;;
    gateway)   repo="Tantrh/gateway";   stem="gateway";    principal="sarvex@gateway" ;;
    hub)       repo="Tantrh/hub";       stem="hub";        principal="sarvex@hub" ;;
    cagebench) repo="Tantrh/cagebench"; stem="cagebench";  principal="sarvex@cagebench" ;;
    *) echo "ERROR: Unknown tool '$slug'." >&2; exit 1 ;;
  esac

  if [ -n "$req_tag" ]; then
    tag="$req_tag"
  else
    tag="$(resolve_latest_tag "$repo")"
  fi

  case "$tag" in
    v*) ver="$(printf '%s' "$tag" | sed 's/^v//; s/-r[0-9][0-9]*$//')" ;;
    *)  echo "ERROR: Tag '$tag' must start with 'v'." >&2; exit 1 ;;
  esac

  archive="${stem}-v${ver}-${TRIPLE}.tar.gz"
  base_url="https://github.com/${repo}/releases/download/${tag}"
  work="$TMP_ROOT/$slug"
  extract="$work/extract"
  mkdir -p "$work" "$extract" "$INSTALL_DIR"

  echo "==> Downloading ${repo} ${tag} (${archive})"
  curl -fsSL "$base_url/SHA256SUMS" -o "$work/SHA256SUMS"
  curl -fsSL "$base_url/SHA256SUMS.sig" -o "$work/SHA256SUMS.sig"
  curl -fsSL "$base_url/$archive" -o "$work/$archive"

  if [ "$VERIFY_SIG" -eq 1 ]; then
    if command -v ssh-keygen >/dev/null 2>&1; then
      ssh-keygen -Y verify -f "$SIGNERS_FILE" -I "$principal" -n file -s "$work/SHA256SUMS.sig" < "$work/SHA256SUMS" >/dev/null
      echo "    Verified SSHSIG for ${principal}"
    elif [ "$REQUIRE_SIG" -eq 1 ]; then
      echo "ERROR: ssh-keygen not found and --require-sig was set." >&2
      exit 1
    else
      echo "    WARN: ssh-keygen not found; skipping SSHSIG verification (SHA-256 still enforced)." >&2
    fi
  fi

  expected="$(awk -v f="$archive" '$2 == f {print tolower($1)}' "$work/SHA256SUMS")"
  if [ -z "$expected" ]; then
    echo "ERROR: Archive '${archive}' not listed in SHA256SUMS." >&2
    exit 1
  fi
  actual="$(sha256_of "$work/$archive" | tr '[:upper:]' '[:lower:]')"
  if [ "$expected" != "$actual" ]; then
    echo "ERROR: SHA-256 mismatch for ${archive} (expected ${expected}, got ${actual})." >&2
    exit 1
  fi
  echo "    Verified SHA-256 (${actual})"

  tar -xzf "$work/$archive" -C "$extract"
  prefix="$(dirname "$INSTALL_DIR")"

  case "$slug" in
    sharbh)
      cp "$extract/bin/srx" "$INSTALL_DIR/srx"
      chmod 755 "$INSTALL_DIR/srx"
      if [ -d "$extract/libexec/sharbh" ]; then
        mkdir -p "$prefix/libexec/sharbh"
        cp -R "$extract/libexec/sharbh/." "$prefix/libexec/sharbh/"
        chmod 755 "$prefix/libexec/sharbh/"*
      fi
      ;;
    shulni)
      for b in srx-sn sn-lsp sn-bridge sn-reg; do
        cp "$extract/bin/$b" "$INSTALL_DIR/$b"
        chmod 755 "$INSTALL_DIR/$b"
      done
      if [ -d "$extract/share/shulni" ]; then
        mkdir -p "$prefix/share/shulni"
        cp -R "$extract/share/shulni/." "$prefix/share/shulni/"
      fi
      ;;
    prangri)
      for b in srx-sbc srx-gui; do
        cp "$extract/bin/$b" "$INSTALL_DIR/$b"
        chmod 755 "$INSTALL_DIR/$b"
      done
      if [ -d "$extract/include/prangri" ]; then
        mkdir -p "$prefix/include/prangri"
        cp -R "$extract/include/prangri/." "$prefix/include/prangri/"
      fi
      ;;
    mandrh)
      cp "$extract/bin/mn" "$INSTALL_DIR/mn"
      chmod 755 "$INSTALL_DIR/mn"
      ;;
    gateway)
      cp "$extract/bin/srx-gateway" "$INSTALL_DIR/srx-gateway"
      chmod 755 "$INSTALL_DIR/srx-gateway"
      ;;
    hub)
      cp "$extract/bin/srx-hub" "$INSTALL_DIR/srx-hub"
      chmod 755 "$INSTALL_DIR/srx-hub"
      ;;
    cagebench)
      cp "$extract/bin/cagebench" "$INSTALL_DIR/cagebench"
      chmod 755 "$INSTALL_DIR/cagebench"
      mkdir -p "$prefix/share/cagebench"
      for d in adapters tasks disputes paper; do
        if [ -d "$extract/$d" ]; then
          rm -rf "$prefix/share/cagebench/$d"
          cp -R "$extract/$d" "$prefix/share/cagebench/$d"
        fi
      done
      ;;
  esac

  echo "    Installed ${slug} (${tag}) into ${INSTALL_DIR}"
}

if [ "$TOOL" = "all" ]; then
  for item in sharbh shulni prangri mandrh gateway hub cagebench; do
    install_one "$item" ""
  done
else
  install_one "$TOOL" "$TAG"
fi

case ":${PATH:-}:" in
  *":$INSTALL_DIR:"*) ;;
  *) echo "NOTE: Add $INSTALL_DIR to your PATH." ;;
esac
