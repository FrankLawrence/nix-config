{ config, lib, pkgs, ... }:
let
  cfg = config.custom.reitti;
  net = "reitti";
  dataDir = "/var/lib/reitti";
  # Shared by every container; see the secret's required keys in secrets/secrets.nix
  envFiles = [ config.age.secrets.reitti.path ];
  common = {
    log-driver = "journald";
    extraOptions = [ "--network=${net}" ];
  };
in
{
  options.custom.reitti.enable = lib.mkEnableOption "Reitti (location tracking) via podman containers";

  config = lib.mkIf cfg.enable {
    # The secret is an env file with:
    #   POSTGRES_PASSWORD=...        (postgis container)
    #   POSTGIS_PASSWORD=...         (reitti, same value as above)
    #   RABBITMQ_DEFAULT_PASS=...    (rabbitmq container)
    #   RABBITMQ_PASSWORD=...        (reitti, same value as above)
    age.secrets.reitti.file = ../../../secrets/reitti.age;

    virtualisation.podman = {
      enable = true;
      autoPrune.enable = true;
      defaultNetwork.settings.dns_enabled = true;
    };
    virtualisation.oci-containers.backend = "podman";
    networking.firewall.interfaces."podman+".allowedUDPPorts = [ 53 ];

    systemd.tmpfiles.rules = [
      "d ${dataDir} 0755 root root -"
      "d ${dataDir}/postgis 0700 root root -"
      "d ${dataDir}/rabbitmq 0755 root root -"
      "d ${dataDir}/redis 0755 root root -"
      "d ${dataDir}/data 0755 root root -"
    ];

    # User-defined network so containers can resolve each other by name
    systemd.services.podman-network-reitti = {
      description = "Create podman network for Reitti";
      wantedBy = [ "multi-user.target" ];
      before = [
        "podman-reitti.service"
        "podman-reitti-postgis.service"
        "podman-reitti-redis.service"
        "podman-reitti-rabbitmq.service"
      ];
      path = [ pkgs.podman ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
      };
      script = "podman network inspect ${net} >/dev/null 2>&1 || podman network create ${net}";
    };

    virtualisation.oci-containers.containers = {
      reitti-postgis = common // {
        image = "postgis/postgis:17-3.5-alpine";
        environment = {
          POSTGRES_USER = "reitti";
          POSTGRES_DB = "reittidb";
        };
        environmentFiles = envFiles;
        volumes = [ "${dataDir}/postgis:/var/lib/postgresql/data" ];
      };

      reitti-redis = common // {
        image = "redis:7-alpine";
        volumes = [ "${dataDir}/redis:/data" ];
      };

      reitti-rabbitmq = common // {
        image = "rabbitmq:3-management-alpine";
        environment.RABBITMQ_DEFAULT_USER = "reitti";
        environmentFiles = envFiles;
        volumes = [ "${dataDir}/rabbitmq:/var/lib/rabbitmq" ];
      };

      reitti = common // {
        image = "dedicatedcode/reitti:latest";
        dependsOn = [ "reitti-postgis" "reitti-redis" "reitti-rabbitmq" ];
        ports = [ "127.0.0.1:4030:8080" ];
        environment = {
          POSTGIS_HOST = "reitti-postgis";
          POSTGIS_PORT = "5432";
          POSTGIS_DB = "reittidb";
          POSTGIS_USER = "reitti";
          REDIS_HOST = "reitti-redis";
          REDIS_PORT = "6379";
          RABBITMQ_HOST = "reitti-rabbitmq";
          RABBITMQ_PORT = "5672";
          RABBITMQ_USER = "reitti";
          ADVERTISE_URI = "https://reitti.wurt.net";
        };
        environmentFiles = envFiles;
        volumes = [ "${dataDir}/data:/data" ];
      };
    };

    custom.glance.monitoredSites = [
      {
        title = "Reitti";
        url = "https://reitti.wurt.net";
        check-url = "http://127.0.0.1:4030";
        icon = "https://cdn.jsdelivr.net/gh/selfhst/icons/svg/reitti.svg";
      }
    ];
  };
}
