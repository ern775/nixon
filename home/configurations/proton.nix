{ config, inputs, ... }:
let
  system = "x86_64-linux";
  custom-nixpkgs = inputs.custom-nixpkgs.packages.${system};
  link = config.lib.file.mkOutOfStoreSymlink;
in
{
  xdg.dataFile = {
    "Steam/compatibilitytools.d/GE-Proton".source = link "${custom-nixpkgs.ge-proton}";
  };
}
