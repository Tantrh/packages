{ lib, stdenvNoCC, fetchurl }:
let
  sources = {
    aarch64-darwin = {
      url = "https://github.com/Tantrh/prangri/releases/download/v0.0.1-r3/prangri-v0.0.1-aarch64-apple-darwin.tar.gz";
      sha256 = "5745cc0d82e319015e1514582655d71e23b72e52732d8748998e023846b623b3";
    };
    x86_64-darwin = {
      url = "https://github.com/Tantrh/prangri/releases/download/v0.0.1-r3/prangri-v0.0.1-x86_64-apple-darwin.tar.gz";
      sha256 = "38ff6f9474fb8470b9be4df2190ffa51afc9f8d2ff53561d17759f046ee723c1";
    };
    x86_64-linux = {
      url = "https://github.com/Tantrh/prangri/releases/download/v0.0.1-r3/prangri-v0.0.1-x86_64-unknown-linux-gnu.tar.gz";
      sha256 = "cc02ff2cb84de4e1adf4477dbdbdb2763d666ac0abdb2b4cb74a0e1d4db019a0";
    };
    aarch64-linux = {
      url = "https://github.com/Tantrh/prangri/releases/download/v0.0.1-r3/prangri-v0.0.1-aarch64-unknown-linux-gnu.tar.gz";
      sha256 = "ee28c6b2cbe9ccfaf3cbab8d7a9c283536800ee05d0b1e7fac2722198d678670";
    };
  };
  srcInfo = sources.${stdenvNoCC.hostPlatform.system} or (throw "Unsupported system: ${stdenvNoCC.hostPlatform.system}");
in
stdenvNoCC.mkDerivation {
  pname = "prangri";
  version = "0.0.1";
  src = fetchurl srcInfo;
  sourceRoot = ".";
  dontFixup = true;
  installPhase = ''
    mkdir -p $out/bin $out/include/prangri $out/share/doc/prangri
    install -m755 bin/srx-sbc bin/srx-gui $out/bin/
    if [ -d include/prangri ]; then cp -R include/prangri/. $out/include/prangri/; fi
    install -m644 LICENSE NOTICE README.md $out/share/doc/prangri/
  '';
  meta = with lib; {
    description = "Prangri pure-Rust GUI toolkit, SBC renderer, and C11 ABI headers";
    homepage = "https://prangri.dev";
    license = licenses.asl20;
    platforms = builtins.attrNames sources;
  };
}
