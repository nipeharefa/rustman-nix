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
  python3,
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
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    (python3.withPackages (ps: [
      ps.icnsutil
      ps.pillow
    ]))
  ];

  buildInputs = lib.optionals stdenv.hostPlatform.isLinux linuxLibs;

  cargoBuildFlags = [ "--no-default-features" ];

  dontCargoUseSystemLibs = true;

  doCheck = false;

  installPhase =
    if stdenv.hostPlatform.isDarwin then
      ''
        runHook preInstall
        mkdir -p $out/Applications/Rustman.app/Contents/MacOS $out/bin
        install -m755 target/*/release/rustman $out/Applications/Rustman.app/Contents/MacOS/rustman
        ln -s ../Applications/Rustman.app/Contents/MacOS/rustman $out/bin/rustman
        runHook postInstall
      ''
    else
      ''
        runHook preInstall
        install -Dm755 target/*/release/rustman $out/bin/rustman
        runHook postInstall
      '';

  postInstall =
    if stdenv.hostPlatform.isDarwin then
      ''
        mkdir -p $out/Applications/Rustman.app/Contents/Resources

        cat > $out/Applications/Rustman.app/Contents/Info.plist <<EOF
        <?xml version="1.0" encoding="UTF-8"?>
        <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
        <plist version="1.0">
        <dict>
          <key>CFBundleExecutable</key>
          <string>rustman</string>
          <key>CFBundleIdentifier</key>
          <string>com.animeshchaudhri.rustman</string>
          <key>CFBundleName</key>
          <string>Rustman</string>
          <key>CFBundleDisplayName</key>
          <string>Rustman</string>
          <key>CFBundleVersion</key>
          <string>${sources.version}</string>
          <key>CFBundleShortVersionString</key>
          <string>${sources.version}</string>
          <key>CFBundlePackageType</key>
          <string>APPL</string>
          <key>CFBundleIconFile</key>
          <string>AppIcon</string>
          <key>NSHighResolutionCapable</key>
          <true/>
          <key>LSMinimumSystemVersion</key>
          <string>11.0</string>
        </dict>
        </plist>
        EOF

        python3 - "$out/Applications/Rustman.app/Contents/Resources/AppIcon.icns" <<'PY'
        import sys
        from io import BytesIO

        import icnsutil
        from PIL import Image

        sizes = [
            ("icp4", 16),
            ("ic11", 32),
            ("icp5", 32),
            ("ic12", 64),
            ("ic07", 128),
            ("ic13", 256),
            ("ic08", 256),
        ]

        source = Image.open("public/icon.png").convert("RGBA")
        icns = icnsutil.IcnsFile()
        for key, size in sizes:
            buffer = BytesIO()
            source.resize((size, size), Image.Resampling.LANCZOS).save(
                buffer, format="PNG"
            )
            icns.add_media(key, data=buffer.getvalue())
        icns.write(sys.argv[1], toc=True)
        PY
      ''
    else
      lib.optionalString stdenv.hostPlatform.isLinux ''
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
