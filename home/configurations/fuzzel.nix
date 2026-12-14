{ ... }: {
  programs.fuzzel = {
    enable = true;
    settings = {
      main = {
        anchor = "bottom-right";
        lines = 15;
        # hide-prompt = true;
        minimal-lines = true;
      };
      key-bindings = {
        cancel = "Control+q Control+c Escape";
      };
    };
  };
}
