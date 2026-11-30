{ ... }: {
  nix.settings.substituters = [ "http://100.122.94.38:5000" ];
  nix.settings.trusted-public-keys = [
    "casper-laptop-1:oS9ZIzwGLy2yl3iQHYycEfDSRye02PdHDIueU0A9FmQ="
  ];
}
