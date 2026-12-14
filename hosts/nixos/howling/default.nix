{ inputs, options, config, pkgs, lib, ... }:

with lib;
{
  imports = [
    inputs.nixos-apple-silicon.nixosModules.apple-silicon-support
    ./hardware-configuration.nix
    ./displays.nix
  ];

  services = {
    gnome.gnome-keyring.enable = true;
    printing.enable = true;
    avahi = {
      enable = true;
      nssmdns4 = true;
      openFirewall = true;
    };

    onedrive.enable = true;
  };


  # gnome-keyring auto login
  security.pam.services.greetd.enableGnomeKeyring = true;

  services.tailscale.enable = true;
  networking.nameservers = [ "100.100.100.100" "8.8.8.8" "1.1.1.1" ];
  networking.search = [ "taildf7228.ts.net" ];
  services.tailscale.useRoutingFeatures = "client";
  networking.firewall.checkReversePath = "loose";

  programs.mosh.enable = true;
  programs.mosh.package = pkgs.my.mosh;

  packages = with pkgs;
    let
      t3code = llm-agents.t3code.override {
        providerPackages = [
          llm-agents.codex
          tailscale
        ];
      };
    in
    [
      bitwarden-cli

      distrobox

      my.stm32cubemx

      (chatgpt.override { codex = null; })
      t3code.out
      t3code.desktop
      llm-agents.codex
      bubblewrap

      typst
      texliveFull
      elan
    ];

  xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk pkgs.xdg-desktop-portal-gnome ];
  services.gnome.at-spi2-core.enable = true; # XXX: Orca

  i18n.inputMethod = {
    type = "fcitx5";
    enable = true;
    fcitx5.waylandFrontend = true;
    fcitx5.addons = with pkgs; [
      stable.rime-data
      stable.fcitx5-rime
      stable.fcitx5-mozc
      stable.fcitx5-gtk
      nur.repos.linyinfeng.rimePackages.rime-cantonese
      nur.repos.linyinfeng.rimePackages.rime-luna-pinyin
    ];
  };
  nixpkgs.overlays = [
    (final: prev: {
      qt6Packages = prev.qt6Packages.overrideScope (qtFinal: qtPrev: {
        fcitx5-with-addons = final.stable.qt6Packages.fcitx5-with-addons;
      });
    })
  ];

  services.xserver.desktopManager.runXdgAutostartIfNone = true;

  services.devmon.enable = true;
  services.gvfs.enable = true;
  services.udisks2.enable = true;
  hm.services.udiskie.enable = true;

  modules = {
    nixos = {
      udev.openocd.enable = true;

      services = {
        transmission.enable = false;
        kanata.enable = true;
      };

      desktop = {
        de.niri.enable = true;

        apps = {
          virt-manager = {
            enable = false;
          };
        };
      };
    };

    managed.docker.enable = true;

    desktop = {
      enable = true;
      browsers.firefox.enable = true;
      term.foot.enable = true;
      office.libreoffice.enable = true;

      communication = {
        discord.enable = true;
        zoom.enable = false;
      };

      apps = {
        thunderbird.enable = true;
        gimp.enable = false;
        zotero.enable = true;
        zathura.enable = true;
        kicad.enable = false;
        obsidian.enable = false;
      };

      utils = {
        imv.enable = true;
        mpv.enable = true;
      };
    };

    shell = {
      fish.enable = true;
      tmux.enable = true;
      default = config.modules.shell.fish.package;

      starship.enable = true;
      utils.enable = true;

      pandoc.enable = true;

      git = {
        gh.enable = true;
        signing = {
          enable = true;
          key = "1DC233DD";
        };
      };
    };

    editors = {
      vscode.enable = true;
      neovim.enable = true;
      default = "nvim";
    };

    services = {
      ssh = {
        enable = true;
      };
      gpg.enable = mkForce true;
    };

    dev = {
      # platformio.enable = true;
    };
  };

  hm.programs.git.includes = [
    {
      condition = "gitdir:~/dev/hkust/";
      contents.user = {
        email = "ncachong@connect.ust.hk";
        signingKey = "6EEB1719";
      };
    }
  ];
}
