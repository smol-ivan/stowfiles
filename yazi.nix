{ pkgs, ... }:

# ──────────────────────────────────────────────────────────────────────────────
# yazi: explorador de archivos en terminal (+ imv como visor de imágenes)
#
# Alacritty no soporta protocolos de imagen, así que yazi NO mostrará previews
# de imágenes aquí. Al abrir una imagen (Enter / o) se lanza imv en su propia
# ventana, y yazi sigue funcionando en la terminal.
#
# Se lanza con `y` (wrapper de shell): al salir con `q` la shell se queda en el
# directorio donde estabas navegando. Con `Q` sales sin cambiar de directorio.
# ──────────────────────────────────────────────────────────────────────────────
#
# CHEATSHEET YAZI
# (son letras, no posiciones físicas: con Colemak-DH vía kanata, `h` es la
#  tecla que dice "h", estés donde la tengas físicamente)
#
#  Navegación
#    h / ←        subir al directorio padre
#    l / → / Enter  entrar a la carpeta / abrir el archivo
#    j / ↓        bajar        k / ↑  subir
#    gg           ir al primer elemento      G  ir al último
#    J / K        scroll del panel de preview
#    H / L        historial atrás / adelante
#    gh           ir a ~         gc  ir a ~/.config      g<Space>  elegir carpeta
#    z            saltar con fzf a una carpeta/archivo (dentro del árbol actual)
#    Z            saltar con zoxide a un directorio visitado antes
#    Tab          panel de info del archivo
#    ~ (o F1)     ayuda: lista TODOS los atajos
#
#  Selección
#    Space        marcar/desmarcar el archivo y bajar
#    v            modo visual (seleccionar un rango con j/k; Esc para salir)
#    Ctrl+a       seleccionar todo        Ctrl+r  invertir selección
#    Esc          cancelar selección
#
#  Operaciones (actúan sobre lo seleccionado, o el archivo bajo el cursor)
#    y            copiar (yank)           x  cortar
#    p            pegar                   P  pegar sobrescribiendo
#    d            mandar a la papelera    D  borrar permanentemente
#    a            crear archivo (termina en / para crear carpeta)
#    r            renombrar
#    ;  o  :      ejecutar un comando de shell
#    Y / X        cancelar el estado de copiado/cortado
#
#  Copiar rutas (prefijo c)
#    cc  ruta completa   cd  carpeta   cf  nombre   cn  nombre sin extensión
#
#  Buscar y filtrar
#    /  /  ?      buscar hacia adelante / atrás (n / N para siguiente/anterior)
#    f            filtrar la lista del directorio actual (Esc para limpiar)
#    s            buscar archivos por nombre (fd) en el árbol actual
#    S            buscar por contenido (ripgrep)
#
#  Orden y vista
#    ,m  ,s  ,c   ordenar por fecha de modif. / tamaño / fecha de creación
#    ,a  ,n  ,e   ordenar alfabéticamente / natural / extensión (mayúscula = reversa)
#    .            mostrar/ocultar archivos ocultos
#
#  Pestañas
#    t            nueva pestaña           1..9  ir a la pestaña N
#    [  ]         pestaña anterior / siguiente
#    {  }         mover la pestaña a izq. / der.      Ctrl+c  cerrar pestaña
#
#  Tareas y salida
#    w            ver gestor de tareas (copias largas, etc.)
#    q            salir (y cd al directorio actual si usaste `y`)
#    Q            salir sin cd
#
#  Abrir con…
#    Enter / l    abrir con el opener por defecto (imágenes → imv)
#    o            abrir        O  elegir con qué abrir (menú interactivo)
#
# CHEATSHEET IMV (visor de imágenes, ventana propia)
#    q            cerrar imv
#    ← / →  (o p / n)   imagen anterior / siguiente
#    gg / G       primera / última imagen del conjunto
#    + / -  (o rueda del mouse)   zoom in / out
#    h j k l      mover (pan) la imagen cuando está ampliada
#    a            tamaño real (100%)      r  restablecer zoom      c  centrar
#    s            cambiar modo de escala (ajustar, rellenar, ninguno…)
#    f            pantalla completa
#    d            mostrar/ocultar overlay con info del archivo
#    Space        pausar/reanudar animación (GIF)
#    t / T        slideshow: más / menos tiempo entre imágenes
#    Tip: `imv carpeta/*.png` o `imv ~/Pictures` abre toda una galería.
#    Lista completa de atajos: `man imv`
# ──────────────────────────────────────────────────────────────────────────────

{
  programs.yazi = {
    enable = true;
    enableZshIntegration = true;
    # `y` = wrapper que hace cd al salir
    shellWrapperName = "y";

    settings = {
      mgr = {
        show_hidden = false;
        sort_by = "natural";
        sort_dir_first = true;
      };

      # Imágenes → imv (ventana aparte, no bloquea la terminal)
      opener.image = [
        {
          run = "imv %s";
          orphan = true;
          desc = "imv";
          for = "unix";
        }
      ];
      open.prepend_rules = [
        {
          mime = "image/*";
          use = "image";
        }
      ];
    };
  };

  home.packages = with pkgs; [
    imv
    # Dependencias opcionales que yazi usa para buscar/previews
    fd
    ripgrep
    fzf
    zoxide
  ];

  # imv también como visor por defecto fuera de yazi (xdg-open, navegador, etc.)
  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "image/png" = "imv.desktop";
      "image/jpeg" = "imv.desktop";
      "image/webp" = "imv.desktop";
      "image/gif" = "imv.desktop";
      "image/bmp" = "imv.desktop";
    };
  };
}
