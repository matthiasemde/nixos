{
  config,
  lib,
  domain,
  mkTraefikLabels,
  getEnvFiles,
  ...
}:
let
  backendNetwork = "authentik-backend";
  cfg = config.authentik;

  env = {
    "AUTHENTIK_EMAIL__HOST" = config.myInfrastructure.smtp.host;
    "AUTHENTIK_EMAIL__PORT" = toString config.myInfrastructure.smtp.port;
    "AUTHENTIK_EMAIL__USE_TLS" = "false";
    "AUTHENTIK_EMAIL__USE_SSL" = "true";
    "AUTHENTIK_EMAIL__TIMEOUT" = "30";
    "AUTHENTIK_EMAIL__FROM" = config.myInfrastructure.smtp.fromAddress;
  };
in
{
  options.authentik = {
    enableStack = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Whether to run the full Authentik stack (database, Redis, server, worker).";
    };
    enableOutpost = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Whether to run the Authentik proxy outpost.";
    };
  };

  config = {
    myVirtualization.networks.${backendNetwork} = lib.mkIf cfg.enableStack "";

    myVirtualization.containers.authentik.database = lib.mkIf cfg.enableStack {
      rawImageReference = "postgres:18@sha256:073e7c8b84e2197f94c8083634640ab37105effe1bc853ca4d5fbece3219b0e8";
      nixSha256 = "sha256-zH0xxBUum8w4fpGFV6r76jI7ayJuXC8G0qY1Dm26opU=";
      environment = env // {
        "POSTGRES_USER" = "authentik";
        "POSTGRES_DB" = "authentik";
      };
      environmentFiles = getEnvFiles "authentik" "database";
      volumes = [
        "/data/services/authentik/database:/var/lib/postgresql/18/docker"
      ];
      networks = [ backendNetwork ];
      cmd = [
        "postgres"
        "-c"
        "log_checkpoints=off"
      ];
      labels = {
        "traefik.enable" = "false";
      };
    };

    myVirtualization.containers.authentik.redis = lib.mkIf cfg.enableStack {
      rawImageReference = "redis:8@sha256:f0957bcaa75fd58a9a1847c1f07caf370579196259d69ac07f2e27b5b389b021";
      nixSha256 = "sha256-CXa5elUnGSjjqWhPDs+vlIuLr/7XLcM19zkQPijjUrY=";
      cmd = [
        "redis-server"
        "--loglevel"
        "warning"
      ];
      networks = [ backendNetwork ];
      labels = {
        "traefik.enable" = "false";
      };
    };

    myVirtualization.containers.authentik.server = lib.mkIf cfg.enableStack {
      rawImageReference = "ghcr.io/goauthentik/server:2026.11.1@sha256:14657b22a2a406c7f33bf4884c6bef5ae69ac328fd9e8df183adccd9b28f1c9d";
      nixSha256 = "sha256-b//81j2gFm3Qj2yY2E2RtttfQ4DEoa4oeSqycUJN1sg=";
      cmd = [ "server" ];
      environment = env // {
        "AUTHENTIK_POSTGRESQL__HOST" = "authentik--database";
        "AUTHENTIK_POSTGRESQL__NAME" = "authentik";
        "AUTHENTIK_POSTGRESQL__USER" = "authentik";
        "AUTHENTIK_REDIS__HOST" = "authentik--redis";
        "AUTHENTIK_LOG_LEVEL" = "warning";
      };
      environmentFiles = getEnvFiles "authentik" "server";
      volumes = [
        "/data/services/authentik/media:/media"
        "/data/services/authentik/custom-templates:/templates"
      ];
      networks = [
        "traefik"
        backendNetwork
      ];
      labels =
        (mkTraefikLabels {
          name = "auth";
          port = "9000";
        })
        // {
          "homepage.group" = "Utilities";
          "homepage.name" = "Authentik";
          "homepage.icon" = "authentik";
          "homepage.href" = "https://auth.${domain}";
          "homepage.description" = "SSO Provider";
        };
    };

    myVirtualization.containers.authentik.worker = lib.mkIf cfg.enableStack {
      rawImageReference = "ghcr.io/goauthentik/server:2026.11.1@sha256:14657b22a2a406c7f33bf4884c6bef5ae69ac328fd9e8df183adccd9b28f1c9d";
      nixSha256 = "sha256-b//81j2gFm3Qj2yY2E2RtttfQ4DEoa4oeSqycUJN1sg=";
      cmd = [ "worker" ];
      environment = env // {
        "AUTHENTIK_POSTGRESQL__HOST" = "authentik--database";
        "AUTHENTIK_POSTGRESQL__NAME" = "authentik";
        "AUTHENTIK_POSTGRESQL__USER" = "authentik";
        "AUTHENTIK_REDIS__HOST" = "authentik--redis";
        "AUTHENTIK_LOG_LEVEL" = "warning";
      };
      environmentFiles = getEnvFiles "authentik" "worker";
      user = "root";
      volumes = [
        "/var/run/docker.sock:/var/run/docker.sock"
        "/data/services/authentik/media:/media"
        "/data/services/authentik/certs:/certs"
        "/data/services/authentik/custom-templates:/templates"
      ];
      networks = [ backendNetwork ];
      labels = {
        "traefik.enable" = "false";
      };
    };

    myVirtualization.containers.authentik.outpost-infra = lib.mkIf cfg.enableOutpost {
      rawImageReference = "ghcr.io/goauthentik/proxy:2026.11.1@sha256:a6a7097b461c4ce4823363e0bd246352a1278edda66bf905d8aaf91e946bc90b";
      nixSha256 = "sha256-kMyTmXPuiJj0VZbNkz7ir1clkIlnRALigWMvksp5YVQ=";
      environment = {
        "AUTHENTIK_HOST" = "https://auth.emdecloud.de";
        "AUTHENTIK_INSECURE" = "true";
        # "AUTHENTIK_TOKEN" = "my-token"; # set via secret-mgmt
        # "AUTHENTIK_LOG_LEVEL" = "warning"; # does not work - log level has to be set in the authentik outpost settings (warning not warn)
      };
      environmentFiles = getEnvFiles "authentik" "outpost-infra";
      networks = [ "traefik" ];
      labels = mkTraefikLabels {
        name = "authentik-outpost-infra";
        port = "9000";
        allowedPaths = [ "/outpost.goauthentik.io/" ];
      };
    };
  };
}
