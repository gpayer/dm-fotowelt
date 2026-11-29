{
  lib,
  stdenv,
  fetchurl,
  _7zz,
  autoPatchelfHook,
  copyDesktopItems,
  imagemagick,
  makeDesktopItem,
  makeWrapper,
  brotli,
  cups,
  dbus,
  expat,
  fontconfig,
  freetype,
  glib,
  gst_all_1,
  libaom,
  libdrm,
  libgbm,
  libglvnd,
  libice,
  libsm,
  libx11,
  libxcb,
  libxcb-cursor,
  libxcb-image,
  libxcb-keysyms,
  libxcb-render-util,
  libxcb-wm,
  libxcomposite,
  libxdamage,
  libxext,
  libxfixes,
  libxkbcommon,
  libxkbfile,
  libxrandr,
  libxtst,
  nspr,
  nss,
  procps,
  python3,
  udev,
  wayland,
  xdg-utils,
  xkeyboard-config,
  xz,
  zlib,
}:

let
  version = "8.2.1";
  appName = "dm Foto by CEWE";
  archive =
    channel: component: upstreamId: hash:
    fetchurl {
      url = "https://dls.photoprintit.com/download/Data/${channel}/hps/${version}/38-${component}-${version}_${upstreamId}.7z";
      inherit hash;
    };
  dm = archive "1320-de_DE";
  generic = archive "generic-data";
in
stdenv.mkDerivation (finalAttrs: {
  pname = "dm-fotowelt";
  inherit version;

  # The vendor index selects these nine archives for Linux x86_64.
  srcs = [
    (dm "linuxexe64" "be6a8c60f2012fd104c49bf63b1117c6"
      "sha256-9AdBw/UIRQxTGUPjbxd+9yzqcCHciTUGrLZir5KUOPU="
    )
    (generic "linuxlib64" "94dba47dd8dc84b83c98488c1e001c3e"
      "sha256-HMk9ww8L/AVVRJMIjbGf9l7uy/OI/m912d0Q9UTCVhU="
    )
    (generic "backgrounds" "e80accf77e97400cdc67e392767e1b7f"
      "sha256-mx4UuSixPfQl5RMsr1wiRlKhqgMx/x1D56xfljs4aRQ="
    )
    (generic "decorations" "a929ff1d1d7705766c179d071324332c"
      "sha256-JJ5tXpdvvaVhiBVbFzNPZ7w73MnAKHruTluS8KqOeig="
    )
    (dm "photofun" "39e8ded62099e0d66576ef5bc85269e1"
      "sha256-4VNBW8ZrvB09IVo8X9qOS+5Ecs3/nP4aDHF3jp3VOKk="
    )
    (dm "resources" "2f787f2a0d2e5692f16a179b735ad631"
      "sha256-sO7/DY4/s1I9wawNvYF2/QjKq8NQXI4M3dIXqfxjk1E="
    )
    (dm "startscreen" "7f589bcc5b936bb114e8f190c0ec67ee"
      "sha256-Z9pCvjT30dPMNyMzvXJT4S+lgKm5kFhTnaQHMxhHOL0="
    )
    (generic "svgcalendars" "3a43dba2838e4fede1f746e2bee1ddfe"
      "sha256-6R6VHIu+hg6UU7gV/1q9GenHo+ykdMK6eWYMaYWheTY="
    )
    (generic "svgtemplates" "2c08bab962565ec54b8e69c3d334aa43"
      "sha256-CKW22J4qbL7aGWNsVI3tmQnmSBwNMIo/vyS6pEDwZxM="
    )
  ];

  nativeBuildInputs = [
    _7zz
    autoPatchelfHook
    copyDesktopItems
    imagemagick
    makeWrapper
    python3
  ];

  buildInputs = [
    stdenv.cc.cc.lib
    brotli
    cups
    dbus
    expat
    fontconfig
    freetype
    glib
    gst_all_1.gstreamer
    gst_all_1.gst-plugins-bad
    gst_all_1.gst-plugins-base
    libaom
    libdrm
    libgbm
    libglvnd
    libice
    libsm
    libx11
    libxcb
    libxcb-cursor
    libxcb-image
    libxcb-keysyms
    libxcb-render-util
    libxcb-wm
    libxcomposite
    libxdamage
    libxext
    libxfixes
    libxkbcommon
    libxkbfile
    libxrandr
    libxtst
    nspr
    nss
    udev
    wayland
    xz
    zlib
  ];

  desktopItems = [
    (makeDesktopItem {
      name = finalAttrs.pname;
      exec = "dm-fotowelt %f";
      icon = finalAttrs.pname;
      desktopName = appName;
      startupWMClass = appName;
      categories = [
        "Graphics"
        "Photography"
      ];
    })
  ];

  dontUnpack = true;
  dontBuild = true;
  dontStrip = true;

  installPhase = ''
    runHook preInstall

    appDir="$out/opt/dm-fotowelt"
    mkdir -p "$appDir"
    for archive in $srcs; do
      7zz x -y -bso0 -bsp0 -o"$appDir" "$archive"
    done

    pushd "$appDir" >/dev/null
    # The original installer creates these aliases after unpacking.
    for library in lib*.so.*; do
      link="$library"
      while [[ "$link" != *.so ]]; do
        link="''${link%.*}"
        if [[ ! -e "$link" ]]; then
          ln -s "$library" "$link"
        fi
      done
    done
    chmod +x "${appName}" 'CEWE Fotoschau' AutoBookService autoBookEventClassifier \
      ffmpeg ffprobe gpuprobe IconExtractor CWQtWebEngineProcess regedit

    # CEWE uses an absolute path when checking for AutoBookService.
    # An equally long command name preserves the compiled QString length.
    python3 - <<'PY'
    from pathlib import Path

    library = Path("libCWCore.so.0")
    original = "/bin/pidof".encode("utf-16-le")
    replacement = "cewe-pidof".encode("utf-16-le")
    contents = library.read_bytes()
    if len(original) != len(replacement) or contents.count(original) != 1:
        raise SystemExit("Recheck the AutoBookService pidof call in libCWCore")
    library.write_bytes(contents.replace(original, replacement))
    PY
    mkdir -p bin
    ln -s "${lib.getExe' procps "pidof"}" bin/cewe-pidof

    # These optional plugins require Qt modules absent from the vendor bundle.
    rm platforms/libqeglfs.so wayland-shell-integration/libwl-shell-plugin.so \
      webview/libqtwebview_webengine.so

    iconDir="$out/share/icons/hicolor/256x256/apps"
    mkdir -p "$iconDir"
    magick 'Resources/keyaccount/32.ico[8]' "$iconDir/dm-fotowelt.png"
    popd >/dev/null

    makeWrapper "$appDir/${appName}" "$out/bin/dm-fotowelt" \
      --prefix PATH : "$appDir/bin:${lib.makeBinPath [ xdg-utils ]}" \
      --set-default XKB_CONFIG_ROOT "${xkeyboard-config}/share/X11/xkb"

    runHook postInstall
  '';

  preFixup = ''
    addAutoPatchelfSearchPath "$out/opt/dm-fotowelt"
  '';

  meta = {
    description = "dm Foto by CEWE photo book editor and ordering software";
    homepage = "https://foto.dm.de/bestellsoftware/download.html";
    license = lib.licenses.unfree;
    mainProgram = "dm-fotowelt";
    platforms = [ "x86_64-linux" ];
  };
})
