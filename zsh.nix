{ pkgs, ... }:

{
  programs.starship.enable = true;
  programs.fzf.enable = true;

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    defaultKeymap = "viins";

    plugins = [
      {
        name = "fzf-tab";
        src = pkgs.zsh-fzf-tab;
        file = "share/fzf-tab/fzf-tab.plugin.zsh";
      }
    ];

    shellAliases = {
      nrs = "sudo nixos-rebuild switch --flake ~/bone/nixosfiles#nixos-smol";
      noct-save = "cp ~/.local/state/noctalia/settings.toml ~/bone/nixosfiles/dotfiles/noctalia/config.toml && git -C ~/bone/nixosfiles diff --stat -- dotfiles/noctalia";
    };
  };

}
