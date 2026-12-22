{ pkgs, inputs, ... }:
let
  mkNeovimConfig = pkgs.callPackage ../mkNeovimConfig.nix { };
  mlscriptGrammar = pkgs.callPackage ../tree-sitter-mlscript.nix { };
in
mkNeovimConfig {
  appName = "nvim-new";
  package = inputs.neovim-nightly-overlay.packages.${pkgs.stdenv.hostPlatform.system}.default;
  configSrc = ./config;

  withNodeJs = true;

  extraPackages = with pkgs; [
    lua-language-server
    nil # nix LSP
    nixpkgs-fmt
    dockerfile-language-server
    copilot-language-server

    texlab

    tinymist
    websocat

    ripgrep
  ];

  plugins = with pkgs.vimPlugins; [
    nvim-treesitter.withAllGrammars
    (pkgs.neovimUtils.grammarToPlugin mlscriptGrammar)
    nvim-lspconfig
    none-ls-nvim

    blink-cmp
    blink-copilot
    lazydev-nvim

    vimtex
    markdown-preview-nvim
    typst-preview-nvim
    nvim-metals
    lean-nvim

    oil-nvim
    leap-nvim

    neogit

    catppuccin-nvim

    nvim-window-picker
    mini-nvim
    plenary-nvim
    nvim-web-devicons
  ];
}
