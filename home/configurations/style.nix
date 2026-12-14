{ pkgs, lib, ... }:
let
  scheme = builtins.fromJSON (
    builtins.readFile (
      pkgs.runCommand "scheme.json" { nativeBuildInputs = [ pkgs.yq-go ]; } ''
        yq -o=json ${pkgs.base16-schemes}/share/themes/tokyo-city-terminal-dark.yaml > $out
      ''
    )
  );

  c = lib.mapAttrs (_: lib.removePrefix "#") (
    lib.filterAttrs (n: _: lib.hasPrefix "base" n) (scheme.palette or scheme)
  );

  h = x: "#${x}";

  font = {
    mono = {
      name = "JetBrainsMono Nerd Font";
      package = pkgs.nerd-fonts.jetbrains-mono;
    };
    sans = {
      name = "Noto Sans";
      package = pkgs.noto-fonts;
    };
    serif = {
      name = "Noto Serif";
      package = pkgs.noto-fonts;
    };
    emoji = {
      name = "Noto Color Emoji";
      package = pkgs.noto-fonts-color-emoji;
    };
    size = 10;
  };

  ansi = [
    c.base00
    c.base08
    c.base0B
    c.base0A
    c.base0D
    c.base0E
    c.base0C
    c.base05
    c.base03
    c.base08
    c.base0B
    c.base0A
    c.base0D
    c.base0E
    c.base0C
    c.base07
  ];

  gtkCss = ''
    @define-color accent_color ${h c.base0D};
    @define-color accent_bg_color ${h c.base0D};
    @define-color accent_fg_color ${h c.base00};
    @define-color destructive_color ${h c.base08};
    @define-color destructive_bg_color ${h c.base08};
    @define-color destructive_fg_color ${h c.base00};
    @define-color success_color ${h c.base0B};
    @define-color success_bg_color ${h c.base0B};
    @define-color success_fg_color ${h c.base00};
    @define-color warning_color ${h c.base0A};
    @define-color warning_bg_color ${h c.base0A};
    @define-color warning_fg_color ${h c.base00};
    @define-color error_color ${h c.base08};
    @define-color error_bg_color ${h c.base08};
    @define-color error_fg_color ${h c.base00};
    @define-color window_bg_color ${h c.base00};
    @define-color window_fg_color ${h c.base05};
    @define-color view_bg_color ${h c.base00};
    @define-color view_fg_color ${h c.base05};
    @define-color headerbar_bg_color ${h c.base01};
    @define-color headerbar_fg_color ${h c.base05};
    @define-color headerbar_border_color ${h c.base02};
    @define-color headerbar_backdrop_color @window_bg_color;
    @define-color card_bg_color ${h c.base01};
    @define-color card_fg_color ${h c.base05};
    @define-color dialog_bg_color ${h c.base01};
    @define-color dialog_fg_color ${h c.base05};
    @define-color popover_bg_color ${h c.base01};
    @define-color popover_fg_color ${h c.base05};
    @define-color sidebar_bg_color ${h c.base01};
    @define-color sidebar_fg_color ${h c.base05};
    @define-color sidebar_backdrop_color ${h c.base00};
    @define-color sidebar_border_color ${h c.base02};
    @define-color secondary_sidebar_bg_color ${h c.base01};
    @define-color secondary_sidebar_fg_color ${h c.base05};
    @define-color thumbnail_bg_color ${h c.base01};
    @define-color thumbnail_fg_color ${h c.base05};
  '';

  discordCss = ''
    :root, .theme-dark, .theme-light {
      --background-primary: ${h c.base00};
      --background-secondary: ${h c.base01};
      --background-secondary-alt: ${h c.base01};
      --background-tertiary: ${h c.base00};
      --background-floating: ${h c.base01};
      --background-accent: ${h c.base02};
      --background-modifier-hover: ${h c.base02}66;
      --background-modifier-selected: ${h c.base02};
      --background-modifier-active: ${h c.base02};
      --channeltextarea-background: ${h c.base01};
      --text-normal: ${h c.base05};
      --text-muted: ${h c.base04};
      --text-link: ${h c.base0D};
      --header-primary: ${h c.base06};
      --header-secondary: ${h c.base04};
      --interactive-normal: ${h c.base04};
      --interactive-hover: ${h c.base05};
      --interactive-active: ${h c.base07};
      --interactive-muted: ${h c.base03};
      --brand-experiment: ${h c.base0D};
      --brand-500: ${h c.base0D};
      --status-positive: ${h c.base0B};
      --status-warning: ${h c.base0A};
      --status-danger: ${h c.base08};
      --scrollbar-thin-thumb: ${h c.base02};
      --scrollbar-auto-thumb: ${h c.base02};
    }
    body, .app-2CXKsg { font-family: "${font.sans.name}", sans-serif; }
    code, pre { font-family: "${font.mono.name}", monospace; }
  '';
in
{
  home.pointerCursor = {
    enable = true;
    name = "Bibata-Modern-Classic";
    package = pkgs.bibata-cursors;
    size = 20;
    gtk.enable = true;
    x11.enable = true;
  };

  home.packages = [
    font.mono.package
    font.sans.package
    font.serif.package
    font.emoji.package
  ];

  fonts.fontconfig = {
    enable = true;
    defaultFonts = {
      monospace = [ font.mono.name ];
      sansSerif = [ font.sans.name ];
      serif = [ font.serif.name ];
      emoji = [ font.emoji.name ];
    };
  };

  gtk = {
    enable = true;
    font = {
      inherit (font.sans) name package;
      size = font.size;
    };
    gtk3.extraCss = gtkCss;
    gtk4.extraCss = gtkCss;
    gtk3.extraConfig.gtk-application-prefer-dark-theme = 1;
    gtk4.extraConfig.gtk-application-prefer-dark-theme = 1;
  };

  dconf.settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";

  xresources.properties = {
    "*.foreground" = h c.base05;
    "*.background" = h c.base00;
    "*.cursorColor" = h c.base05;
    "Xft.dpi" = 96;
  }
  // lib.listToAttrs (lib.imap0 (i: v: lib.nameValuePair "*.color${toString i}" (h v)) ansi);

  programs.kitty = {
    enable = true;
    font = {
      inherit (font.mono) name package;
      size = font.size;
    };
    settings = {
      foreground = h c.base05;
      background = h c.base00;
      background_opacity = "1.0";
      selection_foreground = h c.base00;
      selection_background = h c.base05;
      cursor = h c.base05;
      cursor_text_color = h c.base00;
      url_color = h c.base04;
      active_border_color = h c.base03;
      inactive_border_color = h c.base01;
      bell_border_color = h c.base03;
      active_tab_foreground = h c.base00;
      active_tab_background = h c.base05;
      inactive_tab_foreground = h c.base05;
      inactive_tab_background = h c.base01;
      tab_bar_background = h c.base01;
      mark1_foreground = h c.base00;
      mark1_background = h c.base0D;
      mark2_foreground = h c.base00;
      mark2_background = h c.base0E;
      mark3_foreground = h c.base00;
      mark3_background = h c.base0C;
      color16 = h c.base09;
      color17 = h c.base0F;
      color18 = h c.base01;
      color19 = h c.base02;
      color20 = h c.base04;
      color21 = h c.base06;
    }
    // lib.listToAttrs (lib.imap0 (i: v: lib.nameValuePair "color${toString i}" (h v)) ansi);
  };

  programs.alacritty = {
    enable = true;
    settings = {
      font = {
        normal.family = font.mono.name;
        size = font.size;
      };
      colors = {
        primary = {
          background = h c.base00;
          foreground = h c.base05;
        };
        cursor = {
          text = h c.base00;
          cursor = h c.base05;
        };
        selection = {
          text = h c.base00;
          background = h c.base05;
        };
        normal = {
          black = h c.base00;
          red = h c.base08;
          green = h c.base0B;
          yellow = h c.base0A;
          blue = h c.base0D;
          magenta = h c.base0E;
          cyan = h c.base0C;
          white = h c.base05;
        };
        bright = {
          black = h c.base03;
          red = h c.base08;
          green = h c.base0B;
          yellow = h c.base0A;
          blue = h c.base0D;
          magenta = h c.base0E;
          cyan = h c.base0C;
          white = h c.base07;
        };
        indexed_colors = [
          {
            index = 16;
            color = h c.base09;
          }
          {
            index = 17;
            color = h c.base0F;
          }
          {
            index = 18;
            color = h c.base01;
          }
          {
            index = 19;
            color = h c.base02;
          }
          {
            index = 20;
            color = h c.base04;
          }
          {
            index = 21;
            color = h c.base06;
          }
        ];
      };
    };
  };

  services.mako = {
    enable = true;
    settings = {
      font = "${font.sans.name} ${toString font.size}";
      background-color = h c.base00;
      text-color = h c.base05;
      border-color = h c.base0D;
      progress-color = "over ${h c.base02}";
      "urgency=high".border-color = h c.base09;
    };
  };

  programs.fuzzel = {
    enable = true;
    settings = {
      main.font = "${font.sans.name}:size=${toString font.size}";
      colors = {
        background = "${c.base00}ff";
        text = "${c.base05}ff";
        match = "${c.base0D}ff";
        selection = "${c.base03}ff";
        selection-text = "${c.base05}ff";
        selection-match = "${c.base0D}ff";
        border = "${c.base0D}ff";
      };
    };
  };

  programs.cava = {
    enable = true;
    settings.color = {
      background = "'${h c.base00}'";
      foreground = "'${h c.base0D}'";
    };
  };

  programs.vesktop = {
    enable = true;
    vencord.themes.stylix = discordCss;
    vencord.settings.enabledThemes = [ "stylix.css" ];
  };

  xdg.configFile."Vencord/themes/stylix.theme.css".text = discordCss;
}
