{
  description = "Nix flake for Rustman, a native API testing desktop app";

  nixConfig = {
    extra-substituters = [ "https://neon-grafana.cachix.org" ];
    extra-trusted-public-keys = [
      "neon-grafana.cachix.org-1:ZIw+2WKcF6lKIuVbVvCC/9E8seoNd3upTLPpFUmJYCo="
    ];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    rustman = {
      url = "github:rust-man-org/rustman/25eed9ad6b93c41f7b956af088a8fa56108a6471";
      flake = false;
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      rustman,
    }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      forAllSystems =
        f:
        nixpkgs.lib.genAttrs systems (
          system:
          f (
            import nixpkgs {
              inherit system;
              overlays = [ self.overlays.default ];
            }
          )
        );
    in
    {
      overlays.default =
        final: prev:
        let
          sources = final.callPackage ./sources.nix { src = rustman; };
        in
        {
          rustman = final.callPackage ./rustman.nix { inherit sources; };
          rustman-cli = final.callPackage ./rustman-cli.nix { inherit sources; };
        };

      packages = forAllSystems (pkgs: rec {
        inherit (pkgs) rustman rustman-cli;
        default = rustman;
      });

      apps = forAllSystems (pkgs: rec {
        rustman = {
          type = "app";
          program = "${pkgs.rustman}/bin/rustman";
          meta.description = "Run the Rustman desktop app";
        };
        rustman-cli = {
          type = "app";
          program = "${pkgs.rustman-cli}/bin/rustman-cli";
          meta.description = "Run the Rustman CLI";
        };
        default = rustman;
      });

      checks = forAllSystems (pkgs: {
        inherit (pkgs) rustman rustman-cli;
      });

      formatter = forAllSystems (pkgs: pkgs.nixfmt);
    };
}
