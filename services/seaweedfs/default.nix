{
  domain,
  mkTraefikLabels,
  getEnvFiles,
  getSecretFile,
  ...
}:
{
  myVirtualization.containers.seaweedfs.server = {
    rawImageReference = "chrislusf/seaweedfs:4.56@sha256:0d48da8af95e2ce80422102a17c7dada7b4b8afdec7458ed0a792846c3bb460d";
    nixSha256 = "sha256-LnD8m//VvLQRUDaUzoulAhpiWAuNvsUsOLfpn32dfO0=";
    environmentFiles = getEnvFiles "seaweed" "server";
    volumes = [
      "/s3/services/seaweedfs:/data"
    ];
    networks = [ "traefik" ];
    labels = (
      mkTraefikLabels {
        name = "seaweedfs";
        port = "8333";
      }
    );
  };
}
