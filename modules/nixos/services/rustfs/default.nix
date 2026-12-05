{
  lib,
  config,
  ...
}:

with lib;
with lib.types;
let
  cfg = config.holynix.services.rustfs;
  cfgC = config.holynix.services.cloudflared;
  cfgS = config.holynix.services;
in
{
  options.holynix.services.rustfs = {
    enable = mkEnableOption "Enable RustFS service";
  };

  config = mkIf cfg.enable {
    sops.secrets = {
      "services/rustfs/secrets".restartUnits = [ "rustfs.service" ];
    };

    services = {
      rustfs = {
        enable = true;
        environmentFile = config.sops.secrets."services/rustfs/secrets".path;
        settings = {
          RUSTFS_CONSOLE_ENABLE = "true";
          RUSTFS_ADDRESS = ":9900";
          RUSTFS_CONSOLE_ADDRESS = ":9901";
        };
      };

      caddy = {
        enable = true;
        virtualHosts = {
          "rustfs.${cfgS.publicDomain}" = {
            serverAliases = [ "rustfs.${cfgS.privateDomain}" ];
            extraConfig = ''
              reverse_proxy localhost:9901
            '';
          };
          "s3.${cfgS.publicDomain}" = {
            serverAliases = [ "s3.${cfgS.privateDomain}" ];
            extraConfig = ''
              reverse_proxy localhost:9900
            '';
          };
        };
      };
      cloudflared.tunnels."${cfgC.tunnelId}".ingress."s3.${cfgS.publicDomain}" =
        mkIf cfgC.enable "https://s3.${cfgS.privateDomain}";
    };
  };
}
