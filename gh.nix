{ config, pkgs, ... }:

{
  programs.gh = {
    enable = true;
    settings = {
      # Usa "ssh" o "https" según prefieras clonar repositorios
      git_protocol = "ssh";
      # Habilita o deshabilita preguntas interactivas
      prompt = "enabled";
      # Opcional: define tu editor preferido para mensajes de PR/issues
      editor = "nvim";
    };
  };
}
