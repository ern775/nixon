{ ... }: {
  programs.alacritty = {
    enable = true;
    settings = {
      window = {
        padding = {
          x = 2;
          y = 3;
        };
      };
      selection.save_to_clipboard = true;
    };
  };
}
