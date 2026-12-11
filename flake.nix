{
  description = "adrianchong518's system configurations";

  inputs = {
    devshell.url = "github:numtide/devshell";
    flake-utils.url = "github:numtide/flake-utils";

    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgs-fairydust.url = "github:nixos/nixpkgs/e2587caef70cea85dd97d7daab492899902dbf5d";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    nixpkgs-stable.url = "github:nixos/nixpkgs/nixos-26.05";
    nur.url = "github:nix-community/NUR";

    flake-compat = { url = "github:edolstra/flake-compat"; flake = false; };

    darwin.url = "github:lnl7/nix-darwin";
    darwin.inputs.nixpkgs.follows = "nixpkgs";

    nixos-apple-silicon.url = "github:nix-community/nixos-apple-silicon/3d2325a31f37221e276f721fabac363a65d0cf7d";

    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    nixpkgs-firefox-darwin.url = "github:bandithedoge/nixpkgs-firefox-darwin";

    neovim-nightly-overlay.url = "github:nix-community/neovim-nightly-overlay";
    neovim-nightly-overlay.inputs.nixpkgs.follows = "nixpkgs";

    waybar-mpris = { url = "git+https://git.yaroslavps.com/waybar-mpris"; flake = false; };

    otter-launcher.url = "github:kuokuo123/otter-launcher";
    otter-launcher.inputs.nixpkgs.follows = "nixpkgs";

    cclip = { url = "github:heather7283/cclip"; flake = false; };

    catppuccin.url = "github:catppuccin/nix";
    catppuccin.inputs.nixpkgs.follows = "nixpkgs";

    llm-agents.url = "github:numtide/llm-agents.nix";
    omp.url = "github:can1357/oh-my-pi";
  };

  nixConfig = {
    extra-substituters = [ "https://cache.numtide.com" ];
    extra-trusted-public-keys = [ "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g=" ];
  };

  outputs = inputs @ { self, nixpkgs, home-manager, darwin, flake-utils, ... }:
    let
      inherit (flake-utils.lib) eachDefaultSystemMap;
      inherit (lib.my) mapModules;

      flake = self;

      lib = nixpkgs.lib.extend
        (self: super: {
          my = import ./lib {
            inherit flake inputs;
            lib = self;
          };
          hm = home-manager.lib.hm;
        });
    in
    {
      lib = lib.my;

      packages = eachDefaultSystemMap (system:
        let
          pkgs = import inputs.nixpkgs {
            inherit system;
            config = import ./modules/nixpkgs/_nixpkgs-config.nix;
            overlays = [ (import ./overlays/cuda.nix { }) ]; # XXX: cuda causes issues
          };
        in
        (mapModules (p: pkgs.callPackage p { inherit inputs system; }) ./packages)
        //
        {
          linux-asahi_fairydust =
            let
              pkgs = import inputs.nixpkgs-fairydust {
                inherit system;
                config = import ./modules/nixpkgs/_nixpkgs-config.nix;
                overlays = [ (import ./overlays/cuda.nix { }) ]; # XXX: cuda causes issues
              };
            in
            pkgs.callPackage ./packages/_linux-asahi_fairydust.nix { inherit inputs system; };
        }
      );

      formatter = eachDefaultSystemMap (system:
        let
          pkgs = import inputs.nixpkgs { inherit system; };
        in
        pkgs.writeShellScriptBin "format" ''
          export PATH="${pkgs.lib.makeBinPath [ pkgs.treefmt pkgs.nixpkgs-fmt pkgs.stylua ]}''${PATH:+:$PATH}"
          exec ${pkgs.treefmt}/bin/treefmt "$@"
        ''
      );

      darwinConfigurations = import ./hosts/darwin { inherit inputs lib; };
      nixosConfigurations = import ./hosts/nixos { inherit inputs lib; };

      devShells = eachDefaultSystemMap (system:
        let
          pkgs = import inputs.nixpkgs {
            inherit system;
            overlays = [ inputs.devshell.overlays.default ];
          };
        in
        {
          default = pkgs.devshell.mkShell {
            packages = with pkgs; [
              nil
              lua-language-server
              treefmt
              stylua
              nixpkgs-fmt
              just
              nh
            ];
          };
        }
      );
    };
}
