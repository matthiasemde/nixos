# services/searxng/default.nix
#
# Container naming convention: <service-name>--<component>
#   Use "app" for user-facing web UIs, "server" for background infrastructure.
#   Well-known roles: database, redis, worker, cron, agent, daemon.
#   The virtualization module auto-generates Docker names by joining service and component with "--".
#
# SearXNG metasearch engine at https://search.<domain>, backed by a Valkey
# instance for rate limiting and caching. Odysseus (services/odysseus) consumes
# this instance over the shared "searxng-backend" network.
#
{ domain, mkTraefikLabels, getEnvFiles, ... }:
let
  backendNetwork = "searxng-backend";
in
{
  myVirtualization.networks.${backendNetwork} = "";

  myVirtualization.containers.searxng.app = {
    rawImageReference = "searxng/searxng:2027.1.1-a1085af57@sha256:b29e951c5671d2b4e90135f8cb32e20d2318007e6b5c9dd2fda8a8f9dc77b4d0";
    nixSha256 = "";
    networks = [
      "traefik"
      backendNetwork
    ];
    environment = {
      "SEARXNG_BASE_URL" = "https://search.${domain}/";
      "FORCE_OWNERSHIP" = "false";
    };
    environmentFiles = getEnvFiles "searxng" "app";
    volumes = [
      "/data/services/searxng/cache:/var/cache/searxng"
      "${./config/settings.yml}:/etc/searxng/settings.yml:ro"
    ];
    labels =
      mkTraefikLabels {
        name = "search";
        port = "8080";
      }
      // {
        "homepage.group" = "Utilities";
        "homepage.name" = "SearXNG";
        "homepage.icon" = "searxng";
        "homepage.href" = "https://search.${domain}";
        "homepage.description" = "Privacy-respecting metasearch engine";
      };
  };

  myVirtualization.containers.searxng.redis = {
    rawImageReference = "valkey/valkey:9.2.2@sha256:22f273e7b88e7ff2abfac232b271e59fba00108419728a68208be93ca47cb268";
    nixSha256 = "";
    cmd = [
      "valkey-server"
      "--save"
      "300"
      "1"
      "--save"
      "60"
      "1000"
      "--loglevel"
      "warning"
    ];
    volumes = [ "/data/services/searxng/redis:/data" ];
    networks = [ backendNetwork ];
    labels = {
      "traefik.enable" = "false";
    };
  };
}
