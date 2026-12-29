{ lib, stdenvNoCC, fetchurl }:
let
  sources = {
    aarch64-darwin = {
      url = "https://github.com/Tantrh/gateway/releases/download/v0.0.1/gateway-v0.0.1-aarch64-apple-darwin.tar.gz";
      sha256 = "53be9cad81c3e0529a6c00c1f89ed880d7e3e44dada4b95adcc7c066803b4fea";
    };
    x86_64-darwin = {
      url = "https://github.com/Tantrh/gateway/releases/download/v0.0.1/gateway-v0.0.1-x86_64-apple-darwin.tar.gz";
      sha256 = "41fd0b9fbc974ba24ef876c9effa20b9abf8b976a140d39898a600cfe0b84b54";
    };
    x86_64-linux = {
      url = "https://github.com/Tantrh/gateway/releases/download/v0.0.1/gateway-v0.0.1-x86_64-unknown-linux-gnu.tar.gz";
      sha256 = "c978f866440c508b749079b3ffc76bc7504077b9434c1d96d9ca4459ca1c90c0";
    };
    aarch64-linux = {
      url = "https://github.com/Tantrh/gateway/releases/download/v0.0.1/gateway-v0.0.1-aarch64-unknown-linux-gnu.tar.gz";
      sha256 = "d386d4212fc4f3d3a5123f38317ae427b510c45e4bef4e8df96a037ef70da540";
    };
  };
  srcInfo = sources.${stdenvNoCC.hostPlatform.system} or (throw "Unsupported system: ${stdenvNoCC.hostPlatform.system}");
in
stdenvNoCC.mkDerivation {
  pname = "srx-gateway";
  version = "0.0.1";
  src = fetchurl srcInfo;
  sourceRoot = ".";
  dontFixup = true;
  installPhase = ''
    mkdir -p $out/bin $out/share/doc/srx-gateway
    install -m755 bin/srx-gateway $out/bin/srx-gateway
    install -m644 LICENSE NOTICE README.md $out/share/doc/srx-gateway/
  '';
  meta = with lib; {
    description = "Pure-Rust blind-streaming inference router for Sharbh";
    homepage = "https://sharbh.dev";
    license = licenses.asl20;
    platforms = builtins.attrNames sources;
  };
}
