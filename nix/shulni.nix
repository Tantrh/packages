{ lib, stdenvNoCC, fetchurl }:
let
  sources = {
    aarch64-darwin = {
      url = "https://github.com/Tantrh/shulni/releases/download/v0.0.1/shulni-v0.0.1-aarch64-apple-darwin.tar.gz";
      sha256 = "94ac5fc52bc1fef7f64fbeaf08381bcfb7436cc350e38ce64d959107fbd06d36";
    };
    x86_64-darwin = {
      url = "https://github.com/Tantrh/shulni/releases/download/v0.0.1/shulni-v0.0.1-x86_64-apple-darwin.tar.gz";
      sha256 = "3b3d5b01348c37c70ed07adad56c6a4c21fbcc993fec39821af545e4af7b3d04";
    };
    x86_64-linux = {
      url = "https://github.com/Tantrh/shulni/releases/download/v0.0.1/shulni-v0.0.1-x86_64-unknown-linux-gnu.tar.gz";
      sha256 = "af6ca97da2bdaf0f069be25bb8a5471b36d89c4b8ca66db04c054700c37992b4";
    };
    aarch64-linux = {
      url = "https://github.com/Tantrh/shulni/releases/download/v0.0.1/shulni-v0.0.1-aarch64-unknown-linux-gnu.tar.gz";
      sha256 = "bce1f08332e65af938249385b78042308f9ce1920b1ead1d822ab8ae858fb5c6";
    };
  };
  srcInfo = sources.${stdenvNoCC.hostPlatform.system} or (throw "Unsupported system: ${stdenvNoCC.hostPlatform.system}");
in
stdenvNoCC.mkDerivation {
  pname = "shulni";
  version = "0.0.1";
  src = fetchurl srcInfo;
  sourceRoot = ".";
  dontFixup = true;
  installPhase = ''
    mkdir -p $out/bin $out/share/shulni $out/share/doc/shulni
    install -m755 bin/srx-sn bin/sn-lsp bin/sn-bridge bin/sn-reg $out/bin/
    if [ -d share/shulni/stdlib ]; then cp -R share/shulni/stdlib $out/share/shulni/; fi
    install -m644 LICENSE NOTICE README.md $out/share/doc/shulni/
  '';
  meta = with lib; {
    description = "Shulni systems programming language compiler, LSP, and C11 bridge";
    homepage = "https://shulni.dev";
    license = licenses.asl20;
    platforms = builtins.attrNames sources;
  };
}
