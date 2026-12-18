{
  lib,
  stdenv,
  rustPlatform,
  sources,
  pkg-config,
  cmake,
  perl,
  makeWrapper,
  libxkbcommon,
  libxi,
  libx11,
  libxcb,
  libxcursor,
  libxrandr,
  libxinerama,
  libxext,
  dbus,
  wayland,
  libGL,
  vulkan-loader,
  wayland-scanner,
}:

let
  linuxLibs = [
    libxkbcommon
    libxi
    libx11
    libxcb
    libxcursor
    libxrandr
    libxinerama
    libxext
    dbus
    wayland
    libGL
    vulkan-loader
  ];
in
rustPlatform.buildRustPackage {
  pname = "rustman";
  inherit (sources) version src cargoLock;

  nativeBuildInputs = [
    pkg-config
    cmake
    perl
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    makeWrapper
    wayland-scanner
  ];

  buildInputs = lib.optionals stdenv.hostPlatform.isLinux linuxLibs;

  cargoBuildFlags = [ "--no-default-features" ];

  dontCargoUseSystemLibs = true;

  doCheck = false;

  installPhase = ''
    runHook preInstall
    install -Dm755 target/*/release/rustman $out/bin/rustman
    runHook postInstall
  '';

  postInstall = lib.optionalString stdenv.hostPlatform.isLinux ''
    wrapProgram $out/bin/rustman \
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath linuxLibs}

    install -Dm644 packaging/linux/io.github.animeshchaudhri.rustman.desktop \
      $out/share/applications/io.github.animeshchaudhri.rustman.desktop
    install -Dm644 public/icon.png \
      $out/share/icons/hicolor/256x256/apps/io.github.animeshchaudhri.rustman.png
  '';

  meta = {
    description = "Free, open-source native API testing desktop app built with Rust and iced";
    homepage = "https://github.com/rust-man-org/rustman";
    license = lib.licenses.mit;
    sourceProvenance = with lib.sourceTypes; [ fromSource ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    mainProgram = "rustman";
  };
}
