{ config, inputs, ... }:
let
  system = "x86_64-linux";
  custom-nixpkgs = inputs.custom-nixpkgs.packages.${system};
  link = config.lib.file.mkOutOfStoreSymlink;
in
{
  xdg.dataFile = {
    "Steam/compatibilitytools.d/GE-Proton".source =
      link "${custom-nixpkgs.ge-proton}/share/Steam/compatibilitytools.d/GE-Proton";
    "Steam/compatibilitytools.d/DW-Proton".source =
      link "${custom-nixpkgs.dw-proton}/share/Steam/compatibilitytools.d/DW-Proton";
    "Steam/compatibilitytools.d/Proton-CachyOS".source =
      link "${custom-nixpkgs.proton-cachyos}/share/Steam/compatibilitytools.d/Proton-CachyOS-x86_64-v3";
  };
}
