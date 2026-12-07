{
  lib,
  config,
  ...
}:

with lib;
with lib.types;
let
  cfg = config.holynix.services.prometheus;
  cfgS = config.holynix.services;
  cpe = config.services.prometheus.exporters;

  hostName = config.networking.hostName;

  hasZfs = config.boot.supportedFilesystems.zfs;
in
{
  options.holynix.services.prometheus = {
    enable = mkEnableOption "Enable Prometheus service";
    enableExporters = mkOption {
      type = bool;
      default = true;
      description = "Enable prometheus exporters";
    };
    enableServer = mkOption {
      type = bool;
      default = true;
      description = "Enable prometheus server";
    };
    targets = {
      federate = {
        enable = mkOption {
          type = bool;
          default = false;
          description = "Enable federate host targets";
        };
        targets = mkOption {
          type = listOf str;
          default = [ ];
          description = "List of targets to federate";
        };
      };
      homeassistant = {
        enable = mkOption {
          type = bool;
          default = false;
          description = "Enable the target for Homeassistant.";
        };
        address = mkOption {
          type = str;
          default = "";
          description = "The address of homeassistant without the scheme";
        };
        scheme = mkOption {
          type = enum [
            "http"
            "https"
          ];
          default = "https";
          description = "The scheme of the target";
        };
      };
    };
  };

  config = mkIf cfg.enable {

    sops.secrets."services/prometheus/homeassistant/token" = mkIf cfg.targets.homeassistant.enable {
      restartUnits = [ "prometheus.service" ];
      owner = "prometheus";
      group = "prometheus";
    };
    services = {
      prometheus = {
        enable = cfg.enableServer;
        checkConfig = "syntax-only";
        exporters = mkIf cfg.enableExporters {
          zfs.enable = hasZfs;
          postgres = mkIf config.services.postgresql.enable {
            enable = true;
            runAsLocalSuperUser = true;
          };
          nut = mkIf config.power.ups.enable {
            enable = true;
            nutUser = "exporter";
            passwordPath = config.power.ups.users.exporter.passwordFile;
            nutVariables = [
              "battery.charge"
              "battery.charge.low"
              "battery.runtime"
              "battery.type"
              "device.mfr"
              "device.model"
              "device.serial"
              "device.type"
              "driver.debug"
              "driver.flag.allow_killpower"
              "driver.name"
              "driver.parameter.interrupt_pipe_no_events_tolerance"
              "driver.parameter.pollfreq"
              "driver.parameter.pollinterval"
              "driver.parameter.port"
              "driver.parameter.synchronous"
              "driver.state"
              "driver.version"
              "driver.version.data"
              "driver.version.internal"
              "driver.version.usb"
              "input.transfer.high"
              "input.transfer.low"
              "outlet.1.desc"
              "outlet.1.ecocontrol"
              "outlet.1.id"
              "outlet.1.status"
              "outlet.1.switchable"
              "outlet.2.desc"
              "outlet.2.ecocontrol"
              "outlet.2.id"
              "outlet.2.status"
              "outlet.2.switchable"
              "outlet.desc"
              "outlet.id"
              "outlet.power"
              "outlet.switchable"
              "output.frequency.nominal"
              "output.voltage"
              "output.voltage.nominal"
              "ups.beeper.status"
              "ups.delay.shutdown"
              "ups.delay.start"
              "ups.firmware"
              "ups.load"
              "ups.mfr"
              "ups.model"
              "ups.power.nominal"
              "ups.productid"
              "ups.realpower"
              "ups.serial"
              "ups.status"
              "ups.timer.shutdown"
              "ups.timer.start"
              "ups.vendorid"
            ];
          };
          systemd.enable = true;
          smartctl.enable = true;
          libvirt.enable = config.virtualisation.libvirtd.enable;
          node = {
            enable = true;
            enabledCollectors = [
              "systemd"
              "processes"
            ];
          };
          blackbox = mkIf config.services.caddy.enable {
            enable = true;
            configFile = builtins.toFile "config.yaml" ''
              modules:
                http_2xx:
                  prober: http
                  http:
                    preferred_ip_protocol: "ip4"
                    skip_resolve_phase_with_proxy: true
                    valid_status_codes: [200, 401, 403]
                http_post_2xx:
                  prober: http
                  http:
                    method: POST
                tcp_connect:
                  prober: tcp
                pop3s_banner:
                  prober: tcp
                  tcp:
                    query_response:
                    - expect: "^+OK"
                    tls: true
                    tls_config:
                      insecure_skip_verify: false
                grpc:
                  prober: grpc
                  grpc:
                    tls: true
                    preferred_ip_protocol: "ip4"
                grpc_plain:
                  prober: grpc
                  grpc:
                    tls: false
                    service: "service1"
                ssh_banner:
                  prober: tcp
                  tcp:
                    query_response:
                    - expect: "^SSH-2.0-"
                    - send: "SSH-2.0-blackbox-ssh-check"
                icmp:
                  prober: icmp
                icmp_ttl5:
                  prober: icmp
                  timeout: 5s
                  icmp:
                    ttl: 5
            '';
          };
        };
        scrapeConfigs =
          lists.optional cpe.zfs.enable {
            job_name = "zfs";
            static_configs = [
              {
                labels = {
                  host = hostName;
                };
                targets = [ "localhost:${toString cpe.zfs.port}" ];
              }
            ];
          }
          ++ lists.optional cpe.postgres.enable {
            job_name = "postgres";
            static_configs = [
              {
                labels = {
                  host = hostName;
                };
                targets = [ "localhost:${toString cpe.postgres.port}" ];
              }
            ];
          }
          ++ lists.optional cpe.systemd.enable {
            job_name = "systemd";
            static_configs = [
              {
                labels = {
                  host = hostName;
                };
                targets = [ "localhost:${toString cpe.systemd.port}" ];
              }
            ];
          }
          ++ lists.optional cpe.smartctl.enable {
            job_name = "smartctl";
            static_configs = [
              {
                labels = {
                  host = hostName;
                };
                targets = [ "localhost:${toString cpe.smartctl.port}" ];
              }
            ];
          }
          ++ lists.optional cpe.nut.enable {
            job_name = "nut";
            metrics_path = "ups_metrics";
            static_configs = [
              {
                labels = {
                  host = hostName;
                };
                targets = [ "localhost:${toString cpe.nut.port}" ];
              }
            ];
          }
          ++ lists.optional cpe.libvirt.enable {
            job_name = "libvirt";
            static_configs = [
              {
                labels = {
                  host = hostName;
                };
                targets = [ "localhost:${toString cpe.libvirt.port}" ];
              }
            ];
          }
          ++ lists.optional cpe.node.enable {
            job_name = "node";
            static_configs = [
              {
                labels = {
                  host = hostName;
                };
                targets = [ "localhost:${toString cpe.node.port}" ];
              }
            ];
          }
          ++ lists.optional cpe.blackbox.enable {
            job_name = "blackbox";
            metrics_path = "/probe";
            static_configs = [
              {
                labels = {
                  host = hostName;
                };
                targets = builtins.attrNames config.services.caddy.virtualHosts;
              }
            ];
            params.module = [ "http_2xx" ];
            relabel_configs = [
              {
                source_labels = [ "__address__" ];
                regex = "(.*)";
                replacement = "https://\${1}";
                target_label = "__param_target";
              }
              {
                source_labels = [ "__param_target" ];
                target_label = "instance";
              }
            ]
            ++ lists.optional config.holynix.services.iglu.enable {
              source_labels = [ "__address__" ];
              regex = "(iglu\\.${cfgS.publicDomain})";
              target_label = "__param_target";
              replacement = "https://iglu.${cfgS.publicDomain}/api/v1/iglu/healthcheck";
            }
            ++ [
              {
                target_label = "__address__";
                replacement = "localhost:${toString cpe.blackbox.port}";
              }

            ];
          }
          ++ lists.optional cfg.targets.homeassistant.enable {
            job_name = "homeassistant";
            metrics_path = "/api/prometheus";
            bearer_token_file = config.sops.secrets."services/prometheus/homeassistant/token".path;
            scheme = cfg.targets.homeassistant.scheme;
            static_configs = [
              {
                labels = {
                  host = hostName;
                };
                targets = [ cfg.targets.homeassistant.address ];
              }
            ];
          }
          ++ lists.optional cfg.targets.federate.enable {
            job_name = "federate";
            honor_labels = true;
            metrics_path = "/federate";
            params = {
              "match[]" = [ "{__name__=~\".+\"}" ];
            };
            static_configs = [
              {
                inherit (cfg.targets.federate) targets;
              }
            ];
          };
      };

      caddy = mkIf config.holynix.services.caddy.autoEnable {
        enable = true;
        virtualHosts."prometheus.${cfgS.publicDomain}" = {
          serverAliases = [ "prometheus.${cfgS.privateDomain}" ];
          extraConfig = ''
            reverse_proxy localhost:${toString config.services.prometheus.port}
          '';
        };
      };
    };
    users = {
      users = {
        nut-exporter = {
          isSystemUser = true;
          group = "nut-exporter";
        };
        libvirt-exporter = {
          isSystemUser = true;
          group = "libvirt-exporter";
          extraGroups = mkIf config.virtualisation.libvirtd.enable [
            "kvm"
            "libvirtd"
          ];
        };
      };
      groups = {
        nut-exporter = { };
        libvirt-exporter = { };
      };
    };
    systemd.services.prometheus-nut-exporter.serviceConfig.DynamicUser = lib.mkForce false;
  };
}
