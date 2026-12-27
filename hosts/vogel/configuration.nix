{
  config,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    ./hardware-configuration.nix
  ];

  boot.kernelPackages = pkgs.linuxPackages_latest;

  nixpkgs.config.allowUnfree = true;

  networking.hostName = "vogel";
  networking.wireguard.enable = true;
  networking.wg-quick.interfaces.dachau = {
    configFile = "/etc/wireguard/dachau.conf";
  };

  hardware = {
    keyboard.zsa.enable = true;
    graphics = {
      enable = true;
      enable32Bit = true;
    };
  };

  services.xserver = {
    enable = true;
    videoDrivers = [ "nvidia" ];
    xkb.layout = "de";
  };

  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };

  services.printing = {
    enable = true;
    drivers = with pkgs; [
      hplip
      cups-filters
      cups-browsed
    ];
  };

  hardware.printers = {
    ensurePrinters = [
      {
        name = "HP-OfficeJet";
        location = "Home";
        deviceUri = "ipp://kackdrucker/ipp/print";
        model = "everywhere";
        ppdOptions = {
          PageSize = "A4";
        };
      }
    ];
    ensureDefaultPrinter = "HP-OfficeJet";
  };

  nix.settings = {
    substituters = [
      # "https://niri.cachix.org"
      "https://niri-epireyn.cachix.org"
    ];
    trusted-public-keys = [
      # "niri.cachix.org-1:Wv0OmO7PsuocRKzfDoJ3mulSl7Z6oezYhGhR+3W2964="
      "niri-epireyn.cachix.org-1:tlVyFN7CtsDT+ZcLPS+ekFWeT1X6X4OqvWqbBMyIzFA="
    ];
    trusted-substituters = [
      # "https://niri.cachix.org"
      "https://niri-epireyn.cachix.org"
    ];
    # Required so non-root users are allowed to use the above substituter/keys.
    # Use @wheel for all sudo users, or list your username explicitly.
    trusted-users = [
      "root"
      "@wheel"
    ];
  };

  networking.firewall.enable = true;

  services.greetd = {
    enable = true;

    settings.default_session = {
      command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --cmd niri-session";
      user = "greeter";
    };
  };

  services.gnome.gnome-keyring.enable = true;
  security.pam.services.greetd.enableGnomeKeyring = true;

  services.dbus.enable = true;
  programs.dconf.enable = true;

  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = false;
    powerManagement.finegrained = false;
    open = true;
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.stable;
  };

  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;

    extraConfig.pipewire."99-echo-cancel" = {
      "context.modules" = [
        {
          name = "libpipewire-module-echo-cancel";
          args = {
            "library.name" = "aec/libspa-aec-webrtc";

            "source.props" = {
              "node.name" = "echo-cancel-source";
              "node.description" = "Echo Cancelled Microphone";
            };

            "sink.props" = {
              "node.name" = "echo-cancel-sink";
              "node.description" = "Echo Cancellation Playback";
            };
          };
        }
      ];
    };
  };

  system.autoUpgrade.persistent = true;

  # Configure Yubikey support
  # following https://joinemm.dev/blog/yubikey-nixos-guide and https://github.com/drduh/YubiKey-Guide
  services.udev.packages = [ pkgs.yubikey-personalization ];
  services.pcscd.enable = true;
  security.polkit.enable = true;
  security.polkit.extraConfig = ''
    polkit.addRule(function(action, subject) {
      var actions = ["access_pcsc", "org.debian.pcsc-lite.access_card"];
      if (actions.indexOf(action.id) !== -1 && subject.active && subject.isInGroup("ykusers")) {
        return polkit.Result.YES;
      }
    });
  '';
  security.pam = {
    u2f = {
      enable = true;
      settings = {
        cue = true;
      };
    };
  };

  programs.firefox.enable = true;

  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = false;
    localNetworkGameTransfers.openFirewall = true;
  };

  programs.ausweisapp = {
    enable = true;
    openFirewall = true;
  };

  # Generic command-line automation tool (used for mqtt-remote)
  programs.ydotool.enable = true;

  virtualisation.docker.enable = true;

  environment.systemPackages = with pkgs; [
    wget
    vscode
    teamviewer
    wireguard-tools
    cifs-utils
    age-plugin-yubikey
    tuigreet
  ];

  fileSystems = lib.listToAttrs (
    map
      (share: {
        name = "/mnt/mahler/${share}";
        value = {
          device = "//mahler/${share}";
          fsType = "cifs";
          options = [
            "credentials=/run/secrets/smb-credentials"
            "uid=1000"
            "gid=1000"
            "_netdev"
            "noauto"
            "x-systemd.automount"
            "x-systemd.idle-timeout=60"
            "x-systemd.device-timeout=5s"
            "x-systemd.mount-timeout=30s"
          ];
        };
      })
      [
        "home"
        "files"
        "paperless"
        "navidrome"
        "audiobookshelf"
      ]
  );

  system.stateVersion = "25.11";
}
