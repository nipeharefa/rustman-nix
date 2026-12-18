# rustman-nix

Nix flake for [Rustman](https://github.com/rust-man-org/rustman), a native API testing desktop app built with Rust and iced.

## Packages

- `rustman`: the desktop app, built with `--no-default-features` so the in-app self-updater is disabled.
- `rustman-cli`: the command line collection runner.

Supported systems: `x86_64-linux`, `aarch64-linux`, `aarch64-darwin`.

## Usage

Build or run directly from this flake:

```sh
nix build .#default
nix run .#rustman
nix run .#rustman-cli -- --version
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

Binary caching with Cachix is not configured yet. The next step is adding `cachix/cachix-action@v18`, a `CACHIX_AUTH_TOKEN` repository secret, and a cache name once CI is green.
