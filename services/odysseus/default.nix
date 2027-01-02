# services/odysseus/default.nix
#
# Container naming convention: <service-name>--<component>
#   Use "app" for user-facing web UIs, "server" for background infrastructure.
#   Well-known roles: database, redis, worker, cron, agent, daemon.
#   The virtualization module auto-generates Docker names by joining service and component with "--".
#
# Odysseus self-hosted AI workspace at https://odysseus.<domain>. Implements the
# odysseus and chromadb services from the upstream docker-compose.yml
# (https://github.com/odysseus-dev/odysseus). The bundled searxng container is
# replaced by the dedicated services/searxng service and the bundled ntfy
# container is already provided by services/synapse, so neither is part of
# this service.
#
{
  domain,
  mkTraefikLabels,
  getEnvFiles,
  ...
}:
let
  backendNetwork = "odysseus-backend";
in
{
  myVirtualization.networks.${backendNetwork} = "";

  myVirtualization.containers.odysseus.app = {
    rawImageReference = "ghcr.io/odysseus-dev/odysseus:1.0.9@sha256:ace02f856b71565468978cb04e0cac08f701d13b57d4992eb5a7af3781f1ef4e";
    nixSha256 = "";
    networks = [
      "traefik"
      backendNetwork
      "searxng-backend"
    ];
    # extraOptions = [ "--add-host=host.docker.internal:host-gateway" ];
    environment = {
      "ODYSSEUS_COMPOSE_SPLIT_STORAGE" = "1";
      "ODYSSEUS_BROWSER_MCP_CACHE" = "/app/.local/playwright-mcp-cache";
      "CHROMADB_HOST" = "odysseus--chromadb";
      "CHROMADB_PORT" = "8000";
      "SEARXNG_INSTANCE" = "http://searxng--app:8080";
      "AUTH_ENABLED" = "false";
      "ALLOWED_ORIGINS" = "https://odysseus.${domain}";
      "SECURE_COOKIES" = "true";
      "OAUTH_REDIRECT_BASE_URL" = "https://odysseus.${domain}";
      "PUID" = "1000";
      "PGID" = "1000";
      "TRUSTED_PROXIES" = "172.16.0.0/12";
    };
    environmentFiles = getEnvFiles "odysseus" "app";
    volumes = [
      "/data/services/odysseus/app:/app/data"
      "/data/services/odysseus/logs:/app/logs"
      "/data/services/odysseus/cookbook/ssh:/app/.ssh"
      "/data/services/odysseus/cookbook/huggingface:/app/.cache/huggingface"
      "/data/services/odysseus/cookbook/local:/app/.local"
    ];
    labels =
      mkTraefikLabels {
        name = "odysseus";
        port = "7000";
      }
      // {
        "homepage.group" = "AI";
        "homepage.name" = "Odysseus";
        "homepage.icon" = "mdi-robot-outline";
        "homepage.href" = "https://odysseus.${domain}";
        "homepage.description" = "Self-hosted AI workspace";
      };
  };

  myVirtualization.containers.odysseus.chromadb = {
    rawImageReference = "chromadb/chroma:1.5.9@sha256:abcce7c335e2dab9f11ef629296f7309b09cb19ae4b34da32ac7e34ff5773140";
    nixSha256 = "";
    environment = {
      "ANONYMIZED_TELEMETRY" = "FALSE";
    };
    volumes = [ "/data/services/odysseus/chromadb:/data" ];
    networks = [ backendNetwork ];
    labels = {
      "traefik.enable" = "false";
    };
  };
}
