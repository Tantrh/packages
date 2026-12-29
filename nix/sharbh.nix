{ lib, stdenvNoCC, fetchurl }:
let
  sources = {
    aarch64-darwin = {
      url = "https://github.com/Tantrh/sharbh/releases/download/v0.0.1-r6/sharbh-cli-v0.0.1-aarch64-apple-darwin.tar.gz";
      sha256 = "e386b7c5f9fc5f3d0e908e80a07be92281a0421599a41573873ded57bc8e4874";
    };
    x86_64-darwin = {
      url = "https://github.com/Tantrh/sharbh/releases/download/v0.0.1-r6/sharbh-cli-v0.0.1-x86_64-apple-darwin.tar.gz";
      sha256 = "e7d0d82d46743ec36fed75f6f584873a46cb55361e0dbf15a46a316e56121b87";
    };
    x86_64-linux = {
      url = "https://github.com/Tantrh/sharbh/releases/download/v0.0.1-r6/sharbh-cli-v0.0.1-x86_64-unknown-linux-gnu.tar.gz";
      sha256 = "9ddc1084d097f22558da0dd964e225a10d7580634f3f50ed2f43dab12643fb06";
    };
    aarch64-linux = {
      url = "https://github.com/Tantrh/sharbh/releases/download/v0.0.1-r6/sharbh-cli-v0.0.1-aarch64-unknown-linux-gnu.tar.gz";
      sha256 = "bbc23bef2432e864b9f8490e2a6376a47f661943707a1742431031ce24e9f930";
    };
  };
  srcInfo = sources.${stdenvNoCC.hostPlatform.system} or (throw "Unsupported system: ${stdenvNoCC.hostPlatform.system}");
in
stdenvNoCC.mkDerivation {
  pname = "sharbh";
  version = "0.0.1";
  src = fetchurl srcInfo;
  sourceRoot = ".";
  dontFixup = true;
  installPhase = ''
    mkdir -p $out/bin $out/libexec/sharbh $out/share/doc/sharbh
    install -m755 bin/srx $out/bin/srx
    install -m755 libexec/sharbh/* $out/libexec/sharbh/
    install -m644 LICENSE NOTICE README.md $out/share/doc/sharbh/
  '';
  meta = with lib; {
    description = "Modular pure-Rust Agentic Development Environment (CLI and TUI)";
    homepage = "https://sharbh.dev";
    license = licenses.asl20;
    platforms = builtins.attrNames sources;
  };
}
