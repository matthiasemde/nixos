{
  config,
  lib,
  pkgs,
  getEnvFiles,
  ...
}:
{
  options.frp.configPath = lib.mkOption {
    type = lib.types.path;
    description = "Path to the FRP configuration file.";
  };

  config = {
    myVirtualization.networks."frp-ingress" = "--ipv6";

    myVirtualization.containers.frp.server = {
      rawImageReference = "snowdreamtech/frpc:0.72.0-alpine@sha256:9b33a76393d48e9d85bd217bd2b75b36201e399a6979e019c037da16bbb89e5d";
      nixSha256 = "sha256-BtD/U4cM84TqdGvXftV7vSobkgVkV/ULvXMlGRFKsP0=";
      networks = [
        "frp-ingress"
        "pterodactyl_nw"
      ];
      volumes = [
        "${config.frp.configPath}:/etc/frp/frpc.toml"
      ];
      environmentFiles = getEnvFiles "frp" "server";
      cmd = [
        "frpc"
        "-c"
        "/etc/frp/frpc.toml"
      ];
    };
  };
}
