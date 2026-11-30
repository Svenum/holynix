{ lib, config, ... }:

with lib;
with lib.types;
let
  cfg = config.holynix.services.iglu;
  cfgS = config.holynix.services;
  cfgC = config.holynix.services.cloudflared;
in
{
  options.holynix.services.iglu = {
    enable = mkEnableOption "Enable iglu service";
  };

  config = mkIf cfg.enable {
    sops.secrets = {
      "services/iglu/hashing_secret" = {
        restartUnits = [ "iglu-cache.service" ];
        owner = "iglu";
        group = "iglu";
      };
      "services/iglu/encryption_secret" = {
        restartUnits = [ "iglu-cache.service" ];
        owner = "iglu";
        group = "iglu";
      };
    };
    services = {
      cloudflared.tunnels."${cfgC.tunnelId}".ingress."iglu.${cfgS.publicDomain}" =
        mkIf cfgC.enable "https://iglu.${cfgS.privateDomain}";
      iglu-cache = {
        enable = true;
        database = {
          type = "postgres";
          createLocally = true;
        };
        hashingSecretPath = config.sops.secrets."services/iglu/hashing_secret".path;
        encryptionSecretPath = config.sops.secrets."services/iglu/encryption_secret".path;
        settings = {
          server = {
            hostname = "https://iglu.${cfgS.publicDomain}";
            port = 8082;
          };
          tenants = {
            "default" = {
              name = "default";
              github_username = "Svenum";
              is_public = true;
              priority = 10;
              signing_method = "server";
              ttl = "5w";
              preferred_compression_method = "zstd";
            };
          };
          api_keys."default" = {
            generated = true;
            tenant = "default";
          };
          keypairs."default".tenant = "default";
        };
      };
      caddy = {
        enable = true;
        virtualHosts."iglu.${cfgS.publicDomain}" = {
          serverAliases = [ "iglu.${cfgS.privateDomain}" ];
          extraConfig = ''
            reverse_proxy localhost:${toString config.services.iglu-cache.settings.server.port}
          '';
        };
      };
    };
  };
}
