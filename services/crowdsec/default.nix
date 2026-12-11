# services/crowdsec/default.nix
{
  domain,
  mkTraefikLabels,
  getEnvFiles,
  getSecretFile,
  ...
}:
{
  myVirtualization.containers.crowdsec.server = {
    rawImageReference = "crowdsecurity/crowdsec:v1.8.3-debian@sha256:bf1c6104e5991267c897d4d5adaafc11a869033bde7ef36a146c7029aaac7ea7";
    nixSha256 = "sha256-zyHIe+eTIi1qE2oX8U1mpjZnN72stma0vHq+sy3X1tk=";
    networks = [ "traefik" ];
    environmentFiles = getEnvFiles "crowdsec" "app";
    volumes = [
      "/data/services/crowdsec/config:/etc/crowdsec"
      "${./config.yaml}:/etc/crowdsec/config/config.yaml"
      "/data/services/crowdsec/database:/var/lib/crowdsec/data"
      "${./appsec.yaml}:/etc/crowdsec/acquis.d/appsec.yaml:ro"
    ];
    environment = {
      "COLLECTIONS" = "crowdsecurity/appsec-virtual-patching crowdsecurity/appsec-generic-rules";
    };
    labels = {
        "alloy.metrics.enabled" = "true";
        "alloy.metrics.port" = "6060";
      };
  };
}
