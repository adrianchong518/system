{ inputs, options, config, pkgs, lib, ... }:

with lib;
{
  imports = [
    ./hardware-configuration.nix
    ./displays.nix
  ];

  hardware.sane = {
    enable = true;
    extraBackends = with pkgs; [ sane-airscan hplipWithPlugin ];
    disabledDefaultBackends = [ "escl" ];
  };

  my.user.extraGroups = [ "scanner" "lp" ];

  services.usbmuxd.enable = true;

  services = {
    gnome.gnome-keyring.enable = true;
    printing.enable = true;
    avahi = {
      enable = true;
      nssmdns4 = true;
      openFirewall = true;
    };
    flatpak.enable = true;

    onedrive.enable = true;
  };

  # gnome-keyring auto login
  security.pam.services.greetd.enableGnomeKeyring = true;
  modules.nixos.services.greetd.autoLogin = true;

  environment.systemPackages = with pkgs; [
    powertop
    intel-gpu-tools
    wineWow64Packages.waylandFull
    nvtopPackages.full
  ];

  services.tailscale.enable = true;
  networking.nameservers = [ "100.100.100.100" "8.8.8.8" "1.1.1.1" ];
  networking.search = [ "taildf7228.ts.net" ];
  services.tailscale.useRoutingFeatures = "client";
  networking.firewall.checkReversePath = "loose";

  programs.mosh.enable = true;
  programs.mosh.package = pkgs.my.mosh;

  networking.networkmanager.plugins = [ pkgs.networkmanager-openvpn ];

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

      prismlauncher

      my.stm32cubemx

      simple-scan

      devenv

      distrobox
      winboat

      llm-agents.chatgpt
      llm-agents.codex
      t3code.out
      t3code.desktop
      bubblewrap

      typst
      texliveFull
      elan
    ];

  networking.firewall.allowedTCPPorts = [ 7236 7250 ];
  networking.firewall.allowedUDPPorts = [ 7236 5353 ];
  xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk pkgs.xdg-desktop-portal-gnome ];
  services.gnome.at-spi2-core.enable = true; # XXX: Orca

  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = options.programs.nix-ld.libraries.default ++ (with pkgs; [
    dbus.lib
    libglvnd
    libusb1
    libxkbcommon
    mesa
    SDL2
    systemdLibs
    libice
    libsm
    libxcb
    libxcb-image
    libxcb-keysyms
    libxcb-render-util
    libxcb-wm
  ]);

  virtualisation.docker.storageDriver = "btrfs";
  boot.binfmt = {
    emulatedSystems = [ "aarch64-linux" ];
    registrations.aarch64-linux = {
      fixBinary = true;
      matchCredentials = true;
    };
  };

  programs.appimage = {
    enable = true;
    binfmt = true;
    package = pkgs.appimage-run.override {
      extraPkgs = pkgs: [ pkgs.libxshmfence ];
    };
  };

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
        transmission.enable = true;
        kanata.enable = true;
      };

      desktop = {
        # de.plasma6.enable = true;
        de.hyprland = {
          enable = false;
          extraSettings = {
            env = [
              "WLR_DRM_DEVICES,${config.files.dataHome}/_dri/intel-card:${config.files.dataHome}/_dri/nvidia-card"
            ];
          };
          extraConfig = ''
            device {
              name = asup1207:00-093a:3012-touchpad
              sensitivity = 0.2
            }
          '';
        };

        de.niri.enable = true;

        apps = {
          virt-manager = {
            enable = true;
            gpuPCIE = "0000:00:02.0";
          };
        };
      };
    };

    managed.desktop.gaming.steam.enable = true;
    managed.docker.enable = true;

    desktop = {
      enable = true;
      browsers.firefox.enable = true;
      term.foot.enable = true;
      office.libreoffice.enable = true;

      communication = {
        discord.enable = true;
        zoom.enable = true;
      };

      apps = {
        thunderbird.enable = true;
        gimp.enable = true;
        obsidian.enable = true;
        zotero.enable = true;
        zathura.enable = true;
        kicad.enable = true;
      };

      utils = {
        imv.enable = true;
        mpv.enable = true;
      };
    };

    shell = {
      fish.enable = true;
      default = config.modules.shell.fish.package;

      tmux.enable = true;

      starship.enable = true;
      utils.enable = true;
      # yazi.enable = true;

      pandoc.enable = true;

      git = {
        gh.enable = true;
        signing = {
          enable = true;
          key = "1DC233DD";
        };
      };
      # jujutsu.enable = true;
    };

    editors = {
      vscode.enable = true;
      neovim.enable = true;
      default = "nvim";
    };

    services = {
      ssh = {
        enable = true;
        git = {
          enable = true;
          identityFile = "~/.ssh/id_ed25519_git";
        };
      };
      gpg.enable = true;
    };

    dev = {
      platformio.enable = true;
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
