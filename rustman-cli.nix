{
  lib,
  rustPlatform,
  sources,
}:

rustPlatform.buildRustPackage {
  pname = "rustman-cli";
  inherit (sources) version src cargoLock;

  cargoBuildFlags = [
    "-p"
    "rustman-cli"
  ];

  dontCargoUseSystemLibs = true;

  doCheck = false;

  installPhase = ''
    runHook preInstall
    install -Dm755 target/*/release/rustman-cli $out/bin/rustman-cli
    runHook postInstall
  '';

  meta = {
    description = "Command line collection runner for Rustman";
    homepage = "https://github.com/rust-man-org/rustman";
    license = lib.licenses.mit;
    sourceProvenance = with lib.sourceTypes; [ fromSource ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    mainProgram = "rustman-cli";
  };
}
