{
  pkgs,
  options,
  ...
}:
{
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.networkmanager.enable = true;

  time.timeZone = "Europe/Berlin";

  i18n = {
    defaultLocale = "en_US.UTF-8";
    extraLocaleSettings = {
      LC_ADDRESS = "de_DE.UTF-8";
      LC_IDENTIFICATION = "de_DE.UTF-8";
      LC_MEASUREMENT = "de_DE.UTF-8";
      LC_MONETARY = "de_DE.UTF-8";
      LC_NAME = "de_DE.UTF-8";
      LC_NUMERIC = "de_DE.UTF-8";
      LC_PAPER = "de_DE.UTF-8";
      LC_TELEPHONE = "de_DE.UTF-8";
      LC_TIME = "de_DE.UTF-8";
    };
  };

  console.keyMap = "de";

  nix = {
    settings.experimental-features = [
      "nix-command"
      "flakes"
    ];
    gc = {
      automatic = true;
      dates = "daily";
      options = "--delete-older-than 14d";
    };
    optimise.automatic = true;
  };

  users.users.matthias = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "docker"
      "libvirtd"
      "kvm"
      "ykusers"
      "input" # needed to read events from input devices like zsa consumer control
      "dialout" # used for programming mcus
      "ydotool" # used to access the ydotool socket
      "lpadmin" # used to administer printers
    ];
    linger = true;
    shell = pkgs.zsh;
  };

  programs.zsh.enable = true;

  environment.systemPackages = with pkgs; [
    vim
    git
    usbutils
    python314
  ];

  system.autoUpgrade = {
    enable = true;
    flake = "github:matthiasemde/nixos";
    dates = "*-*-* 05:00:00 Europe/Berlin";
    upgrade = false;
    allowReboot = false;
  };

  services.journald =
    if options.services.journald ? settings then
      {
        settings.Journal.MaxRetentionSec = "1day";
      }
    else
      {
        extraConfig = "MaxRetentionSec=1day";
      };
}
