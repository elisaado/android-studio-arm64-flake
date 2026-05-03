{
  description = "Unofficial Android Studio aarch64-linux package for NixOS";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    {
      self,
      nixpkgs,
    }:
    let
      system = "aarch64-linux";
      pkgs = import nixpkgs { inherit system; };
      android-studio = pkgs.callPackage ./package.nix { };
    in
    {
      packages.${system} = {
        default = android-studio;
        android-studio-aarch64 = android-studio;
      };
    };
}
