# rustman-nix

Nix flake for [Rustman](https://github.com/rust-man-org/rustman), a native API testing desktop app built with Rust and iced.

## Packages

- `rustman`: the desktop app, built with `--no-default-features` so the in-app self-updater is disabled. On macOS it ships `Applications/Rustman.app` and a `bin/rustman` symlink.
- `rustman-cli`: the command line collection runner.

Supported systems: `x86_64-linux`, `aarch64-linux`, `aarch64-darwin`.

Builds are cached on Cachix at `https://neon-grafana.cachix.org` with public key `neon-grafana.cachix.org-1:ZIw+2WKcF6lKIuVbVvCC/9E8seoNd3upTLPpFUmJYCo=`.

## Usage

Build or run directly from this flake:

```sh
nix build .#default
nix run .#rustman
nix run .#rustman-cli -- --version
```

On macOS, open the app bundle with:

```sh
open result/Applications/Rustman.app
```

The bundle is not signed or notarized. To use the cache manually:

```sh
nix --extra-experimental-features "nix-command flakes" build .#default \
  --option extra-substituters https://neon-grafana.cachix.org \
  --option extra-trusted-public-keys "neon-grafana.cachix.org-1:ZIw+2WKcF6lKIuVbVvCC/9E8seoNd3upTLPpFUmJYCo="
```

## Import into another flake

Use the package directly:

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    rustman-nix = {
      url = "github:nipeharefa/rustman-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nixpkgs, rustman-nix, ... }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
    in
    {
      packages.${system}.default = rustman-nix.packages.${system}.rustman;
    };
}
```

Or apply the overlay:

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    rustman-nix = {
      url = "github:nipeharefa/rustman-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nixpkgs, rustman-nix, ... }:
    {
      nixosConfigurations.my-host = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          ({ pkgs, ... }: {
            nixpkgs.overlays = [ rustman-nix.overlays.default ];
            environment.systemPackages = [ pkgs.rustman pkgs.rustman-cli ];
          })
        ];
      };
    };
}
```

## Layout

Rustman is pinned as a non-flake `rustman` input in `flake.nix`. `sources.nix` holds the package version and the hashes for the two Cargo git dependencies (`iced-code-editor` and `rustman-engine`).

To update Rustman:

1. Change the `rustman` input revision in `flake.nix` and run `nix flake lock` to update `flake.lock`.
2. Update `version` and the Cargo git hashes in `sources.nix`. If a git dependency moved, `nix build .#rustman` reports the expected hash.

## CI and caching

`.github/workflows/ci.yml` checks the flake and builds `rustman` and `rustman-cli` natively on Linux x86_64, Linux aarch64, and macOS arm64 using GitHub Actions. It also verifies that a second flake can import this one.

CI uses `cachix/cachix-action@v18` with the repository variable `CACHIX_CACHE_NAME` (`neon-grafana`) and secret `CACHIX_AUTH_TOKEN`. Pushes to `main` and manual runs upload build results to `https://neon-grafana.cachix.org`; pull requests only read from the cache.

To use the cache outside this flake:

```nix
nix.settings = {
  extra-substituters = [ "https://neon-grafana.cachix.org" ];
  extra-trusted-public-keys = [
    "neon-grafana.cachix.org-1:ZIw+2WKcF6lKIuVbVvCC/9E8seoNd3upTLPpFUmJYCo="
  ];
};
```
