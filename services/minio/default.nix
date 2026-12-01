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
  myVirtualization.containers.minio.migration = {
    rawImageReference = "rclone/rclone:latest@sha256:7cbeec24a44f206067597c0368be4de90ae19a64d5113c7d1938bd737a81e466";
    nixSha256 = "sha256-yr210X+9A+A2CIwMzmQkZDr+XFm9mp0eB2cf5fYWi38=";
    environmentFiles = getEnvFiles "minio" "migration";
    networks = [ "traefik" ];
    cmd = [
      "copy"
      "--transfers"
      "32"
      "--checkers"
      "32"
      "--checksum"
      "minio:kopia-remote-backup"
      "seaweedfs:emdecloud-remote-backup"
    ];
  };
}
