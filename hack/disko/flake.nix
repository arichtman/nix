# sudo nixos-rebuild boot --flake .#mymachine
# sudo nix run 'github:nix-community/disko/latest#disko-install' -- --write-efi-boot-entries --flake '/etc/nixos#mymachine' --disk data1 /dev/sda --disk data2 /dev/sdb --disk system /dev/sdd
{
  inputs.nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
  inputs.disko.url = "github:nix-community/disko/latest";
  inputs.disko.inputs.nixpkgs.follows = "nixpkgs";

  outputs = {
    self,
    disko,
    nixpkgs,
  }: {
    nixosConfigurations.mymachine = nixpkgs.legacyPackages.x86_64-linux.nixos [
      ./configuration.nix
      ./disko-config.nix
      disko.nixosModules.disko
    ];
  };
}
