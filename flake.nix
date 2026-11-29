{
  description = "dm Foto by CEWE Bestellsoftware für NixOS";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

  outputs =
    { nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfreePredicate = pkg: nixpkgs.lib.getName pkg == "dm-fotowelt";
      };
    in
    {
      packages.${system} = rec {
        dm-fotowelt = pkgs.callPackage ./package.nix { };
        default = dm-fotowelt;
      };
    };
}
