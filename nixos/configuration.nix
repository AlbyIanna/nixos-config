# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, ... }:

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
    ];
  # Bootloader.
  boot = {
    plymouth.enable = false;
    loader = {
      systemd-boot = {
        enable = true;
          configurationLimit = 3;
      };
      efi = {
        canTouchEfiVariables = true;
      };
    };
    extraModulePackages = with config.boot.kernelPackages; [
      v4l2loopback
    ];

    kernelModules = [ "v4l2loopback" ];
  };


  # Automatic garbage collection
  nix.gc = {
    automatic = true;
    dates = "daily";
    options = "--delete-older-than 7d";
  };

  # Automatic store optimization
  nix.settings = {
    auto-optimise-store = true;
    substituters = [ "https://cache.nixos.org" ];
    builders-use-substitutes = true;
  };


  networking = {
    hostName = "nixos";
    networkmanager.enable = true; # Enable networking
  };

  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Set your time zone.
  time.timeZone = "Europe/Rome";

  # Select internationalisation properties.
  i18n = {
    defaultLocale = "en_US.UTF-8";
    extraLocaleSettings = {
      LC_ADDRESS = "it_IT.UTF-8";
      LC_IDENTIFICATION = "it_IT.UTF-8";
      LC_MEASUREMENT = "it_IT.UTF-8";
      LC_MONETARY = "it_IT.UTF-8";
      LC_NAME = "it_IT.UTF-8";
      LC_NUMERIC = "it_IT.UTF-8";
      LC_PAPER = "it_IT.UTF-8";
      LC_TELEPHONE = "it_IT.UTF-8";
      LC_TIME = "it_IT.UTF-8";
    };
  };

  services = {
    xserver = {
      enable = true;

      # Enable the GNOME Desktop Environment.
      displayManager.gdm.enable = true;
      desktopManager.gnome.enable = true;

      # Configure keymap in X11
      xkb = {
        layout = "us";
        variant = "";
      };
    };

    # Enable CUPS to print documents.
    printing.enable = true;

    # Enable sound with pipewire.
    pulseaudio.enable = false;
    
    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      # If you want to use JACK applications, uncomment this
      #jack.enable = true;

      # use the example session manager (no others are packaged yet so this is enabled by default,
      # no need to redefine it in your config for now)
      #media-session.enable = true;
    };

    postgresql = {
      enable = true;
      package = pkgs.postgresql_15;
      dataDir = "/var/lib/postgresql/15/data";
    };
  };

  security.rtkit.enable = true;

  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.alberto = {
    isNormalUser = true;
    description = "Alberto";
    extraGroups = [ "networkmanager" "wheel" ];
    packages = with pkgs; [
    #  thunderbird
    ];
  };

  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = false;
    powerManagement.finegrained = false;
    open = false;  # Use proprietary drivers
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.stable;
  };
  hardware.graphics.enable = true;

  # Install firefox.
  programs.firefox.enable = true;

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # List packages installed in system profile. To search, run:
  # $ nix search wget
 
  environment = {
    systemPackages = with pkgs; [
      vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
      wget
      lf
      git
      openssl
      nodejs_24  
      python3  
      zlib  
      stdenv.cc.cc.lib  
      sqlite  
      ollama  
      nmap
      busybox
      lsof
      docker
      tmux
      postgresql_15
      postgresql15Packages.pgvector
      python312
      python312Packages.pip
      python312Packages.psycopg2
      python312Packages.venvShellHook
      libpq
      python3Packages.flask
      steam
      steamcmd
      steam-tui

      # for playwright 
      playwright
      playwright-driver
#      playwright-test
#      glib
#      nss
#      nspr
#      atk
#      at-spi2-core
#      cups
#      expat
#      xorg.libxcb
#      libxkbcommon
#      cairo
#      pango
#      systemd
#      alsa-lib
#      mesa
#      dbus
    ];

    variables = {
      EDITOR = "vim";
      PLAYWRIGHT_BROWSERS_PATH = "${pkgs.playwright-driver.browsers}";
      PLAYWRIGHT_SKIP_VALIDATE_HOST_REQUIREMENTS = "true";
    };
  };

  # Set vim as default text editor
  programs.vim = {
    enable = true;
    defaultEditor = true;
  };

  services.open-webui.enable = true;

  # Some programs need SUID wrappers, can be configured further or are started in user sessions.
  programs.mtr.enable = true;
  programs.gnupg.agent = {
    enable = true;
    enableSSHSupport = true;
  };

  programs.direnv.enable = true;

  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true; # Open ports in the firewall for Steam Remote Play
    dedicatedServer.openFirewall = true; # Open ports in the firewall for Source Dedicated Server
    localNetworkGameTransfers.openFirewall = true; # Open ports in the firewall for Steam Local Network Game Transfers
  };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  services.openssh = {
    enable = true;

    # Security settings
    settings = {
      # Disable password authentication (more secure, use only after setting up keys)
      PasswordAuthentication = false;
    
      # Disable root login or only allow with keys
      PermitRootLogin = "prohibit-password";  # or "no" for maximum security
    
      # Port (default is 22, change if needed)
      Port = 22;
    
      # Only allow specific users (recommended)
      AllowUsers = [ "alberto" ];
    
      # Additional security settings
      PubkeyAuthentication = true;
      AuthorizedKeysFile = ".ssh/authorized_keys";
    
      # Disable empty passwords
      PermitEmptyPasswords = false;
    
      # Protocol version
      Protocol = 2;
    };

    # Open firewall port automatically
    openFirewall = true;
  };

   # Ollama with CUDA acceleration for RTX 3060  
  services.ollama = {  
    enable = true;  
    acceleration = "cuda";  # Enable CUDA for your RTX 3060  
 
  # Good models for RTX 3060 (12GB VRAM)  
    loadModels = [   
      "llama3.2:3b"        # ~2GB VRAM - very fast  
      "mistral:7b"         # ~4GB VRAM - good balance  
      "llama3.1:8b"        # ~5GB VRAM - more capable  
      "codellama:7b"       # ~4GB VRAM - great for coding  
      "nomic-embed-text"   # Add this for embeddings  
    ];  
  };

  virtualisation.docker = {
    enable = true;
    rootless.enable = true;
  };



  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "25.05"; # Did you read the comment?

}

