{
  description = "Tantrh pure-Rust tools and ADE toolchain";
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  outputs = { self, nixpkgs }:
    let
      systems = [ "aarch64-darwin" "x86_64-darwin" "x86_64-linux" "aarch64-linux" ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
    in {
      packages = forAllSystems (system:
        let pkgs = import nixpkgs { inherit system; };
        in {
          sharbh = pkgs.callPackage ./nix/sharbh.nix {};
          shulni = pkgs.callPackage ./nix/shulni.nix {};
          prangri = pkgs.callPackage ./nix/prangri.nix {};
          mandrh = pkgs.callPackage ./nix/mandrh.nix {};
          srx-gateway = pkgs.callPackage ./nix/srx-gateway.nix {};
          srx-hub = pkgs.callPackage ./nix/srx-hub.nix {};
          cagebench = pkgs.callPackage ./nix/cagebench.nix {};
          default = pkgs.callPackage ./nix/sharbh.nix {};
        });
    };
}
