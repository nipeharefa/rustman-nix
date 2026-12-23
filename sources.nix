{ src }:
rec {
  version = (builtins.fromTOML (builtins.readFile "${src}/Cargo.toml")).package.version;

  inherit src;

  cargoLock = {
    lockFile = "${src}/Cargo.lock";
    outputHashes = {
      "iced-code-editor-0.3.13" = "sha256-q2jsr+R6ipu4mGowd+6X3iEAx5qhhXCTKpHo+omdU5s=";
      "rustman-engine-0.1.1" = "sha256-DDBYZS206MEcg6H6huPT8ZkhFpuI0Cime+aewUFQgZA=";
    };
  };
}
