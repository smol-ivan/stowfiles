{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:

let
  dotfiles = "${config.home.homeDirectory}/bone/nixosfiles/dotfiles";
  create_symlink = path: config.lib.file.mkOutOfStoreSymlink path;
  configs = {
    alacritty = "alacritty";
    hypr = "hypr";
    # noctalia = "noctalia";
    kanata = "kanata";
    MangoHud = "MangoHud";
  };
in
{

  imports = [
    inputs.zen-browser.homeModules.beta
    ./nvimnvf.nix
    ./zsh.nix
    ./tmux.nix
    ./vscodium.nix
    ./gh.nix
    ./yazi.nix
  ];

  home.username = "chattini";
  home.homeDirectory = "/home/chattini";
  home.stateVersion = "26.05";

  home.sessionPath = [
    "$HOME/.local/bin"
  ];

  # Clone the wallpapers repo (used by noctalia) on a fresh machine.
  # Only runs when the directory is missing, so it never touches an existing
  # copy. A failed clone (e.g. no network yet) only warns; the next switch
  # tries again.
  home.activation.cloneWallpapers = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    dir="${config.home.homeDirectory}/bone/wallpapers"
    if [ ! -d "$dir" ]; then
      run mkdir -p "$(dirname "$dir")"
      if GIT_TERMINAL_PROMPT=0 run ${pkgs.git}/bin/git clone --depth 1 https://github.com/smol-ivan/wallpapers.git "$dir"; then
        # Pull over HTTPS, push over SSH
        run ${pkgs.git}/bin/git -C "$dir" remote set-url --push origin git@github.com:smol-ivan/wallpapers.git
      else
        warnEcho "Could not clone wallpapers into $dir, will retry on the next switch"
      fi
    fi
  '';

  xdg.configFile =
    (builtins.mapAttrs (name: subpath: {
      source = create_symlink "${dotfiles}/${subpath}";
      recursive = true;
    }) configs)
    // {
      "uwsm/env".text = ''
        export XCURSOR_SIZE=24
        export HYPRCURSOR_SIZE=24
        export LIBVA_DRIVER_NAME=nvidia
        export __GLX_VENDOR_LIBRARY_NAME=nvidia
        export NVD_BACKEND=direct
      '';
    };

  programs.noctalia = {
    enable = true;
    systemd.enable = true;
    # Snapshot of the GUI settings (~/.local/state/noctalia/settings.toml).
    # Refresh it with the `noct-save` alias after changing things in the GUI.
    settings = ./dotfiles/noctalia/config.toml;
    customPalettes."red-mc" = ./dotfiles/noctalia/palettes/red-mc.json;
  };

  home.pointerCursor = {
    enable = true;
    gtk.enable = true;
    # x11.enable = true;
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Classic";
    size = 24;
  };

  programs.git = {
    enable = true;
    settings.user = {
      name = "Ivan Gordillo";
      email = "gordillosolis@icloud.com";
    };
  };

  programs.antigravity-cli.enable = true;
  programs.github-copilot-cli.enable = true;

  programs.zen-browser = {
    enable = true;
    setAsDefaultBrowser = true;

    profiles.default.presets.catppuccin = {
      enable = true;
      flavor = "Mocha";
      accent = "Mauve";
    };
    profiles.default.presets.betterfox.enable = true;
    # profiles.default.presets.arkenfox.enable = true;
  };

  home.packages = with pkgs; [
    tmux-sessionizer
    lazygit
    pavucontrol
    zathura
    ani-cli
    btop
    tree
    leaf-markdown-viewer
    telegram-desktop
  ];

}
