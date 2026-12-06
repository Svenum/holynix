{
  lib,
  config,
  pkgs,
  ...
}:

with lib;
with lib.types;
let
  cfg = config.holynix.services.kaneo;
  cfgC = config.holynix.services.cloudflared;
  cfgS = config.holynix.services;
in
{
  options.holynix.services.kaneo = {
    enable = lib.mkEnableOption "Enable kaneo";
  };

  imports = [
    (lib.mkIf cfg.enable (import ./docker-compose.nix { inherit config lib pkgs; }))
  ];

  config = mkIf cfg.enable {
    sops.secrets = {
      "services/kaneo/secrets".restartUnits = [
        "podman-kaneo-kaneo.service"
        "podman-kaneo-postgres.service"
      ];
      "services/kaneo/postgres".restartUnits = [
        "podman-kaneo-kaneo.service"
        "podman-kaneo-postgres.service"
      ];
    };

    virtualisation.oci-containers.containers = {
      "kaneo-kaneo" = {
        environmentFiles = [
          config.sops.secrets."services/kaneo/secrets".path
          config.sops.secrets."services/kaneo/postgres".path
        ];
        environment = {
          KANEO_CLIENT_URL = "https://kaneo.${cfgS.publicDomain}";
          DISABLE_GUEST_ACCESS = "true";
          DISABLE_PASSWORD_REGISTRATION = "true";
        };
      };
      "kaneo-postgres" = {
        environmentFiles = [
          config.sops.secrets."services/kaneo/postgres".path
        ];
      };
    };

    services = {
      cloudflared.tunnels."${cfgC.tunnelId}".ingress."kaneo.${cfgS.publicDomain}" =
        mkIf cfgC.enable "https://kaneo.${cfgS.privateDomain}";
      caddy = {
        enable = true;
        virtualHosts."kaneo.${cfgS.publicDomain}" = {
          serverAliases = [ "kaneo.${cfgS.privateDomain}" ];
          extraConfig = ''
            reverse_proxy localhost:5173
          '';
        };
      };
    };
  };
}
