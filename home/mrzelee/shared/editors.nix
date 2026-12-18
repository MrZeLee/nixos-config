{
  pkgs,
  lib,
  config,
  isLinux,
  isDarwin,
  isX86_64,
  ...
}:
let
  wrapGL = config.lib.nixGL.wrap;
in
{
  home.sessionVariables = {
    LIBSQLITE = "${pkgs.sqlite.out}/lib/libsqlite3.so";
  };

  home.packages =
    with pkgs;
    [
      # Neovim and dependencies

      neovim
      # Neovim
      wl-clipboard
      ## LSP
      lua-language-server
      marksman
      ruff
      ## img-clip
      # pngpaste # For MacOs
      ## Mason Core
      zip
      unzip
      wget
      curl
      gzip
      gnutar # bash sh
      ## Mason Languages
      ###Formatters
      stylua
      prettier
      prettierd
      markdown-toc
      markdownlint-cli2
      python3Packages.pylatexenc
      sqlite
      #### xmllint
      libxml2
      #### nix
      nil
      nixfmt
      statix

      ## diffview
      mercurial

      ## grup-far
      ast-grep

      go
      php83
      php83Packages.composer
      lua51Packages.lua
      lua51Packages.luarocks
      julia-bin
      (python312.withPackages (
        ps: with ps; [
          pip
          flatlatex
        ]
      ))
      uv
      pipx
      rustc
      cargo
      nodejs_24
      zulu
      texliveFull
      ## Treesitter
      tree-sitter
      gcc # nodejs_22 git
      ## Telescope
      ripgrep
      fd
      ## VimTex
      pstree
      #MarkdownPreview
      yarn

      # VSCode
      (wrapGL vscode)
      glibc
      (postgresql.withPackages (pp: [
        pp.pgvector
      ]))

      # Document viewers
      (wrapGL zathura)
    ]
    ++ lib.optionals isLinux [
      ## VimTex dependencies
      xdotool
    ]
    ++ lib.optionals (isLinux && isX86_64) [
      (wrapGL typora)
    ]
    ++ lib.optionals isDarwin [
    ];
}
