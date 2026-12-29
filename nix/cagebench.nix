{ lib, stdenvNoCC, fetchurl }:
let
  sources = {
    aarch64-darwin = {
      url = "https://github.com/Tantrh/cagebench/releases/download/v0.0.1-r3/cagebench-v0.0.1-aarch64-apple-darwin.tar.gz";
      sha256 = "513b228bde11bfe4b9503f1b40b04f164b814a86ccd5abf12effa219ca020eb7";
    };
    x86_64-darwin = {
      url = "https://github.com/Tantrh/cagebench/releases/download/v0.0.1-r3/cagebench-v0.0.1-x86_64-apple-darwin.tar.gz";
      sha256 = "1d354af387bf0d0f55c6b7eef0002fad2ca5eab5ba54ea2c82b5cb54edb326e2";
    };
    x86_64-linux = {
      url = "https://github.com/Tantrh/cagebench/releases/download/v0.0.1-r3/cagebench-v0.0.1-x86_64-unknown-linux-gnu.tar.gz";
      sha256 = "b161ea45da631fa28f3bbb9dd3dee76c807687c32af017eeada16fe5c3bcf990";
    };
    aarch64-linux = {
      url = "https://github.com/Tantrh/cagebench/releases/download/v0.0.1-r3/cagebench-v0.0.1-aarch64-unknown-linux-gnu.tar.gz";
      sha256 = "03ebdd3c2edb89d44904ad248a6b6b79b191021babc7b9bbb97a2dceae87f891";
    };
  };
  srcInfo = sources.${stdenvNoCC.hostPlatform.system} or (throw "Unsupported system: ${stdenvNoCC.hostPlatform.system}");
in
stdenvNoCC.mkDerivation {
  pname = "cagebench";
  version = "0.0.1";
  src = fetchurl srcInfo;
  sourceRoot = ".";
  dontFixup = true;
  installPhase = ''
    mkdir -p $out/bin $out/share/cagebench $out/share/doc/cagebench
    install -m755 bin/cagebench $out/bin/cagebench
    cp -R adapters tasks disputes paper $out/share/cagebench/
    install -m644 LICENSE LICENSE-CODE LICENSE-DATA NOTICE README.md $out/share/doc/cagebench/
  '';
  meta = with lib; {
    description = "Open-source ADE default confinement and MCP boundary benchmark";
    homepage = "https://tantrh.com";
    license = licenses.asl20;
    platforms = builtins.attrNames sources;
  };
}
