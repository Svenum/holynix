{
  nixConfig = {
    extra-substituters = [
      # nix community's cache server
      "https://nix-community.cachix.org"

      # catppuccin
      "https://catppuccin.cachix.org"

      # jellyfin
      "https://cache.flox.dev"

      # cuda
      "https://cache.nixos-cuda.org"

      # raspberry
      "https://nixos-raspberrypi.cachix.org"

      # noctalia
      "https://noctalia.cachix.org"
    ];
    extra-trusted-public-keys = [
      # nix community's cache server public key
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="

      # catppuccin
      "catppuccin.cachix.org-1:noG/4HkbhJb+lUAdKrph6LaozJvAeEEZj4N732IysmU="

      # jellyfin
      "flox-cache-public-1:7F4OyH7ZCnFhcze3fJdfyXYLQw/aV7GEed86nQ7IsOs="

      # cuda
      "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="

      # raspberry
      "nixos-raspberrypi.cachix.org-1:4iMO9LXa8BqhU+Rpg6LQKiGa2lsNh/j2oiYLNOQ5sPI="

      # noctalia
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
    ];
  };
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    laminix = {
      url = "github:jackboykin/laminix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    git-hooks.url = "github:cachix/git-hooks.nix";

    snowfall-lib = {
      url = "github:anntnzrb/snowfall-lib";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        home-manager.follows = "home-manager";
      };
    };

    nixvim.url = "github:nix-community/nixvim";

    nixVirt = {
      url = "github:AshleyYakeley/NixVirt";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.2.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-hardware.url = "github:NixOS/nixos-hardware/master";

    nixos-raspberrypi.url = "github:nvmd/nixos-raspberrypi/main";

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    catppuccin.url = "github:catppuccin/nix";

    nix-flatpak.url = "github:gmodena/nix-flatpak";

    authentik = {
      url = "github:nix-community/authentik-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    iglu = {
      url = "github:iglu-sh/iglu/v0.1.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    umbriel.url = "github:noctalia-dev/umbriel";
    noctalia.url = "github:noctalia-dev/noctalia";
  };

  outputs =
    inputs:
    let
      lib = inputs.snowfall-lib.mkLib {
        nixpkgs = inputs.nixpkgs-patcher;
        inherit inputs;
        src = ./.;
        snowfall = {
          namespace = "holynix";
          meta = {
            name = "holynix";
            title = "Holy Nix";
          };
        };
      };
    in
    lib.mkFlake {
      channels-config = {
        allowUnfree = true;
        nvidia.acceptLicense = true;
        #cudaSupport = true;
      };

      systems = {
        modules.nixos = with inputs; [
          home-manager.nixosModules.home-manager
          sops-nix.nixosModules.sops
          catppuccin.nixosModules.catppuccin
          disko.nixosModules.disko
          authentik.nixosModules.default
          laminix.nixosModules.default
          iglu.nixosModules.default
          umbriel.nixosModules.default
          noctalia.nixosModules.default
        ];

        hosts = {
          kage = {
            modules = with inputs; [
              nixos-hardware.nixosModules.raspberry-pi-5
              nixos-raspberrypi.nixosModules.raspberry-pi-5.base
              nixos-raspberrypi.nixosModules.sd-image
              nixos-raspberrypi.lib.inject-overlays
              nixos-raspberrypi.lib.inject-overlays-global
              nixos-raspberrypi.nixosModules.trusted-nix-caches
              nixos-raspberrypi.nixosModules.nixpkgs-rpi
            ];
            specialArgs = {
              inherit (inputs) nixos-raspberrypi;
            };
          };
          toku = {
            modules = with inputs; [
              nixos-raspberrypi.nixosModules.raspberry-pi-4.base
              nixos-raspberrypi.nixosModules.sd-image
              nixos-raspberrypi.lib.inject-overlays
              nixos-raspberrypi.lib.inject-overlays-global
              nixos-raspberrypi.nixosModules.trusted-nix-caches
              nixos-raspberrypi.nixosModules.nixpkgs-rpi
            ];
            specialArgs = {
              inherit (inputs) nixos-raspberrypi;
            };
          };

          Yon.modules = with inputs; [
            nixos-hardware.nixosModules.framework-16-7040-amd
          ];
        };
      };

      homes.modules = with inputs; [
        plasma-manager.homeModules.plasma-manager
        catppuccin.homeModules.catppuccin
        nixvim.homeModules.nixvim
      ];

    };
}
