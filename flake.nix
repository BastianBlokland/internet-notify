{
  description = "internet-notify";

  inputs = {
    nixpkgs.url = "nixpkgs/nixos-26.05";
  };

  outputs =
    { nixpkgs, ... }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
      tmpDir = "/tmp/internet-notify";
    in
    {
      packages = forAllSystems (pkgs: {
        default = pkgs.buildGoModule {
          pname = "internet-notify";
          version = "0.1.0";
          src = ./.;
          vendorHash = "sha256-fqIa6n49xl3MgS4MShDsfVKyiQUt506XW0MYG8yrwwc=";
          proxyVendor = true;

          meta = {
            description = "A simple tool to give you Desktop Notifications about internet connectivity.";
            mainProgram = "internet-notify";
          };
        };
      });

      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          packages = [
            pkgs.nixfmt

            pkgs.go
            pkgs.gopls
            pkgs.go-tools
            pkgs.delve
          ];

          # Avoid polluting our home directory.
          GOPATH = "${tmpDir}/go";
          GOENV = "${tmpDir}/go/env";
          GOCACHE = "${tmpDir}/go/cache";
          GOMODCACHE = "${tmpDir}/go/pkg/mod";
          GOTELEMETRYDIR = "${tmpDir}/go/telemetry";
        };
      });
    };
}
