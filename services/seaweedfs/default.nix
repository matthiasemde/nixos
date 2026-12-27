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
    environment = {
      WEED_MAINTENANCE_BALANCE_ENABLED = "false";
      WEED_MAINTENANCE_ERASURE_CODING_ENABLED = "false";
      WEED_MAINTENANCE_VACUUM_ENABLED = "false";
    };
    environmentFiles = getEnvFiles "seaweed" "server";
    volumes = [
      "/s3/services/seaweedfs:/data"
    ];
    networks = [ "traefik" ];
    cmd = [
      "mini"
      "-admin.allowInsecureBind=false"
      "-admin.port.legacy=0"
    ];
    labels =
      (mkTraefikLabels {
        name = "seaweedfs";
        port = "8333";
      })
      // (mkTraefikLabels {
        name = "seaweedfs-admin";
        port = "12535";
        useInfraForwardAuth = true;
      });
  };
}
