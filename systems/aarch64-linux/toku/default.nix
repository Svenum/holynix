{ lib, ... }:
let
  ip = "172.16.0.13";
in
{

  holynix = {
    boot.enable = false;
    shell.zsh.enable = true;
    locale.name = "en_DE";
    systemType.server.enable = true;
    tools.cliTools.enable = true;
    network = {
      enable = true;
      useIWD = false;
    };
    users = {
      "holynix" = {
        isSudoUser = true;
        initialPassword = "test123";
        uid = 1000;
        authorizedKeys = [
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDGEUe5V5fMgoSTe1kWfi8OxNhxuYIcd35gIp6Zxzkrv"
        ];
      };
    };
    services = {
      publicDomain = "holypenguin.net";
      prometheus.enable = true;
      tailscale = {
        enable = true;
      };
    };
    sops = {
      defaultSopsFile = ../../../secrets/toku/default.yaml;
      enableHostKey = true;
    };
  };

  networking = {
    hostId = "04ddd1dc";
  };

  hardware.deviceTree = {
    enable = true;
  };
}
