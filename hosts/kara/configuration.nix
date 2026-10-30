{
  config,
  lib,
  pkgs,
  inputs,
  options,
  ...
}:
let
  username = "shannony";
  userDescription = "Shannon Yang";
  hostName = "kara";
  stateVersion = "25.05";
in
{

  imports = [
    ./hardware-configuration.nix
    ../../modules/hypr-desktop.nix
    ../../modules/sound.nix
    ../../modules/theme.nix
    ../../modules/locale.nix
    inputs.nixos-hardware.nixosModules.framework-amd-ai-300-series
  ];

  system.stateVersion = stateVersion;
  boot.kernelPackages = pkgs.linuxPackages_latest;
  boot.loader = {
    limine = {
      enable = true;
      style.wallpapers = [../../wallpaper/stefan-stefancik-TPv9dh822VA-unsplash.jpg];
      style.graphicalTerminal.background = "EF000000";
    };
    efi = {
      canTouchEfiVariables = true;
      efiSysMountPoint = "/boot";
    };
  };

  hardware = {
    graphics.enable = true;
    nvidia.modesetting.enable = true;
    bluetooth = {
      enable = true;
      powerOnBoot = true;
      settings = {
        General = {
          Experimental = true;
          FastConnectable = true;
        };
        Policy = {
          AutoEnable = true;
        };
      };
    };
  };

  services.udisks2.enable = true;
  services.printing.enable = true;
  services.upower.enable = true;

  services.journald.settings.Journal = {
    SystemMaxUse = "100M";
  };

  networking = {
    hostName = hostName;
    networkmanager.enable = true;
    timeServers = options.networking.timeServers.default ++ [ "pool.ntp.org" ];
    firewall.allowedTCPPorts = [ ];
  };

  virtualisation = {
    podman = {
      enable = true;
      dockerCompat = true;
      defaultNetwork.settings.dns_enabled = true;
    };
  };

  valkyrie-desktop.hypr = {
    enable = true;
    greetd = true;
  };

  nixpkgs.config.allowUnfree = true;

  programs = {
    steam.enable = true;
    localsend = {
      enable = true;
      openFirewall = true;
    };
  };

  environment.systemPackages = with pkgs; [

    # Basic utilities
    git
    vim
    wget
    tmux
    gum
    fastfetch
    podman-compose

    # Noctalia
    noctalia
  ];

  nix.settings.experimental-features = ["nix-command" "flakes"];

  home-manager = {
    extraSpecialArgs = {inherit inputs; };
    users.${username} = import ./user.nix;
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "backup";
  };

    users = {
    mutableUsers = true;
    users.${username} = {
      isNormalUser = true;
      description = userDescription;
      extraGroups = [
        "networkmanager"
        "wheel"
        "podman"
      ];
    };
  };

}
