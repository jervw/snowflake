{
  lib,
  stdenvNoCC,
  fetchurl,
  dpkg,
  makeShellWrapper,
  autoPatchelfHook,
  alsa-lib,
  at-spi2-atk,
  at-spi2-core,
  atk,
  cairo,
  cups,
  dbus,
  expat,
  libGL,
  libdrm,
  libgbm,
  libxkbcommon,
  nspr,
  nss,
  gtk3,
  systemd,
  libx11,
  libxcb,
  libxcomposite,
  libxdamage,
  libxext,
  libxfixes,
  libxrandr,
  libxscrnsaver,
  wrapGAppsHook4,
  gjs,
  gtk4,
  gtk4-layer-shell,
  glib,
  pango,
  graphene,
  gdk-pixbuf,
  gobject-introspection,
  libnotify,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "cider";
  version = "4.1.0";

  src = fetchurl {
    url = "https://repo.cider.sh/apt/pool/main/cider_${finalAttrs.version}_amd64.deb";
    hash = "sha256-k4f9O+0CYT+PU+V5uTr2mEAj9CQZgwoECf6lpVT+79M=";
  };

  dontWrapGApps = true;

  # ANGLE dlopens libEGL/libGLESv2 at runtime
  appendRunpaths = [(lib.makeLibraryPath [libGL])];

  nativeBuildInputs = [
    dpkg
    makeShellWrapper
    autoPatchelfHook
    wrapGAppsHook4
    gobject-introspection
  ];

  # Typelibs for the GJS tray player (resources/gjs/tray-player.js)
  buildInputs = [
    alsa-lib
    at-spi2-atk
    at-spi2-core
    atk
    cairo
    cups
    dbus
    expat
    libdrm
    libgbm
    libxkbcommon
    nspr
    nss
    gtk3
    systemd
    libx11
    libxcb
    libxcomposite
    libxdamage
    libxext
    libxfixes
    libxrandr
    libxscrnsaver

    glib
    gtk4
    gtk4-layer-shell
    pango
    graphene
    gdk-pixbuf
  ];

  unpackPhase = ''
    runHook preUnpack
    dpkg-deb --fsys-tarfile $src | tar --extract
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall

    # This Cider ships a Widevine-enabled Electron fork (it uses the
    # `components` API), so the bundled runtime is patched and used as-is
    # instead of nixpkgs' electron.
    mkdir -p $out/share
    cp -r usr/lib/cider $out/share/cider
    rm $out/share/cider/chrome-sandbox
    find $out/share/cider/resources/app.asar.unpacked/dist/main/node_modules/koffi/build/koffi \
      -mindepth 1 -maxdepth 1 -not -name linux_x64 -exec rm -r {} +

    install -Dm444 usr/share/applications/cider.desktop -t $out/share/applications
    install -Dm444 usr/share/pixmaps/cider.png \
      $out/share/icons/hicolor/1024x1024/apps/cider.png

    runHook postInstall
  '';

  postFixup = ''
    makeShellWrapper $out/share/cider/Cider $out/bin/cider \
      "''${gappsWrapperArgs[@]}" \
      --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}" \
      --prefix PATH : ${lib.makeBinPath [gjs libnotify]} \
      --set CIDER_GJS_PATH ${lib.getExe gjs}
  '';

  meta = {
    description = "Cider, the rewritten cross-platform Apple Music client";
    homepage = "https://cider.sh";
    license = lib.licenses.unfree;
    sourceProvenance = [lib.sourceTypes.binaryNativeCode];
    mainProgram = "cider";
    platforms = ["x86_64-linux"];
    hydraPlatforms = [];
  };
})
