{ lib, stdenvNoCC, fetchurl }:
let
  sources = {
    aarch64-darwin = {
      url = "https://github.com/Tantrh/mandrh/releases/download/v0.0.1-r1/mandrh-v0.0.1-aarch64-apple-darwin.tar.gz";
      sha256 = "15dc58d9cc1186f127d02096410ed54382ed653a62f9e6458a71d9a55c6c3a1b";
    };
    x86_64-darwin = {
      url = "https://github.com/Tantrh/mandrh/releases/download/v0.0.1-r1/mandrh-v0.0.1-x86_64-apple-darwin.tar.gz";
      sha256 = "95a6557d0e6fa78c42e84f94f811538036e10129c8abb22ba9fd30d82ff94070";
    };
    x86_64-linux = {
      url = "https://github.com/Tantrh/mandrh/releases/download/v0.0.1-r1/mandrh-v0.0.1-x86_64-unknown-linux-gnu.tar.gz";
      sha256 = "8b84a6d6f89e3503a3a849f2b14367950f70e0d6fb26a24d3701fd5314a4843a";
    };
    aarch64-linux = {
      url = "https://github.com/Tantrh/mandrh/releases/download/v0.0.1-r1/mandrh-v0.0.1-aarch64-unknown-linux-gnu.tar.gz";
      sha256 = "f8f15507d888f67d44f188ba4e4154ace411d477562b32fa5320aea4365cccee";
    };
  };
  srcInfo = sources.${stdenvNoCC.hostPlatform.system} or (throw "Unsupported system: ${stdenvNoCC.hostPlatform.system}");
in
stdenvNoCC.mkDerivation {
  pname = "mandrh";
  version = "0.0.1";
  src = fetchurl srcInfo;
  sourceRoot = ".";
  dontFixup = true;
  installPhase = ''
    mkdir -p $out/bin $out/share/doc/mandrh
    install -m755 bin/mn $out/bin/mn
    install -m644 LICENSE NOTICE README.md $out/share/doc/mandrh/
  '';
  meta = with lib; {
    description = "Mandrh capability-isolated Agentic Operating System lifecycle CLI";
    homepage = "https://mandrh.dev";
    license = licenses.asl20;
    platforms = builtins.attrNames sources;
  };
}
