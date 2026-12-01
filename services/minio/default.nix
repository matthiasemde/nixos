{
  domain,
  mkTraefikLabels,
  getEnvFiles,
  getSecretFile,
  ...
}:
{
  myVirtualization.containers.minio.server = {
    rawImageReference = "quay.io/minio/aistor/minio:RELEASE.2026-05-28T20-50-32Z@sha256:107cf2014a9583c74c11e3cdbd6903d89c2244355886b89ce532f4ecae9c23f3";
    nixSha256 = "sha256-SNU6ZYaPzZg7h4yKD2pWwlJwRQhovHNQ9jHOgyttfls=";
    environmentFiles = getEnvFiles "minio" "server-env";
    environment = {
      # "MINIO_ROOT_USER" =
      # "MINIO_ROOT_PASSWORD" =
    };
    volumes = [
      "/s3/data:/data"
      "${getSecretFile "minio" "server" "license"}:/minio.license:ro"
    ];
    networks = [ "traefik" ];
    cmd = [
      "minio"
      "server"
      "/data"
      "--license"
      "/minio.license"
    ];
    labels =
      (mkTraefikLabels {
        name = "minio";
        port = "9000";
      })
      // (mkTraefikLabels {
        name = "minio-console";
        port = "9001";
      });
  };
}
