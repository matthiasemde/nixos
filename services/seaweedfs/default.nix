{
  domain,
  mkTraefikLabels,
  getEnvFiles,
  getSecretFile,
  ...
}:
{
  myVirtualization.containers.seaweedfs.server = {
    rawImageReference = "chrislusf/seaweedfs:4.59@sha256:0ae9cc12ad39b7e8a6dcbe492051e4087cb260dc42c6dbcf006eca3a81a94c44";
    nixSha256 = "sha256-DirsxNbYlOwEEs48WnfwTaq2drmlBpQWMyU1+DiaUf0=";
    environment = {
      WEED_MAINTENANCE_BALANCE_ENABLED = "false";
      WEED_MAINTENANCE_ERASURE_CODING_ENABLED = "false";
      WEED_MAINTENANCE_VACUUM_ENABLED = "false";
      WEED_V = "0"; # verbosity
      WEED_STDERRTHRESHOULD = "3";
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
