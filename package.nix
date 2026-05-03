{
  lib,
  stdenv,
  buildFHSEnv,
  fetchurl,
  makeWrapper,
  autoPatchelfHook,
  addDriverRunpath,
  pigz,
  xz,
  bash,
  coreutils,
  findutils,
  gnused,

  zlib,
  glib,
  nss,
  nspr,
  freetype,
  fontconfig,
  libGL,
  libGLU,
  mesa,
  expat,
  libdrm,

  libx11,
  libxext,
  libxrender,
  libxtst,
  libxi,
  libxfixes,
  libxcursor,
  libxrandr,
  libxcomposite,
  libxdamage,
  libxcb,
  xcbutil,
  xcbutilwm,
  xcbutilimage,
  xcbutilkeysyms,
  xcbutilrenderutil,

  libxkbcommon,
  wayland,
  dbus,
  at-spi2-atk,
  at-spi2-core,
  gtk3,
  cairo,
  pango,
  harfbuzz,
  libpng,
  libjpeg,
  cups,
  alsa-lib,
  udev,
  libpulseaudio,
  libsecret,
  krb5,
  openssl,
  icu,
  sqlite,
  ncurses5,
  runCommand,
  cacert,

  makeDesktopItem,
  copyDesktopItems,
  runtimeShell,
  writeScriptBin,
}:
let
  asVersion = "2025.3.4.6";
  asVersionName = "panda4";
  ideaVersion = "2025.2.6.2";

  jbrVersionTag = "21.0.10-linux-aarch64-b1163.110";
  sdkRelease = "36.0.2";
  ndkVersion = "r29";
  ndkBuildNumber = "29.0.14206865";

  androidStudioSrc = fetchurl {
    url = "https://redirector.gvt1.com/edgedl/android/studio/ide-zips/${asVersion}/android-studio-${asVersionName}-linux.tar.gz";
    sha256 = "sha256-Mqf/CayqOLSNYciIK+5+ITAiqLoNHxbABzOA+stQn9M=";
  };

  ideaSrc = fetchurl {
    url = "https://download-cdn.jetbrains.com/idea/ideaIC-${ideaVersion}-aarch64.tar.gz";
    sha256 = "sha256-MKzxhE5RyXCupXd9BA8/CXJGrzZlgtlYZNRm/QDYVkw=";
  };

  jbrSrc = fetchurl {
    url = "https://cache-redirector.jetbrains.com/intellij-jbr/jbrsdk_ft-${jbrVersionTag}.tar.gz";
    sha256 = "sha256-C1EL7oM63z/vOdTZxFqFQKKqatgRS4BgLCopfK8xdTc=";
  };

  sdkSrc = fetchurl {
    url = "https://github.com/HomuHomu833/android-sdk-custom/releases/download/${sdkRelease}/android-sdk-aarch64-linux-musl.tar.xz";
    sha256 = "sha256-WnDzgXOuTkZcZh5gDnuRrvK7K48zVQVOQBYxxmjs0o8=";
  };

  ndkSrc = fetchurl {
    url = "https://github.com/HomuHomu833/android-ndk-custom/releases/download/${ndkVersion}/android-ndk-${ndkVersion}-aarch64-linux-android.tar.xz";
    sha256 = "sha256-y34r4jyQKfko2mG/21MUp/97rpcsTsVcNTuwjEh00V0=";
  };

  fhsEnv = buildFHSEnv {
    pname = "android-studio-fhs-env";
    version = asVersion;
    multiPkgs = pkgs: [
      ncurses5

      # Flutter can only search for certs Fedora-way.
      (runCommand "fedoracert" { } ''
        mkdir -p $out/etc/pki/tls/
        ln -s ${cacert}/etc/ssl/certs $out/etc/pki/tls/certs
      '')
    ];
  };

  # TODO: make this point to a local dir, "android-studio-non-fhs" is a global, which means that if this package is installed twice with different versions, it will always point to one specific version
  entry = writeScriptBin "android-studio" ''
    #!${runtimeShell}
    exec ${fhsEnv}/bin/android-studio-fhs-env "android-studio-non-fhs" "$@"
  '';

in
stdenv.mkDerivation {
  pname = "android-studio-aarch64";
  version = asVersion;

  desktopItems = [
    (makeDesktopItem {
      name = "android-studio-aarch64";
      desktopName = "Android Studio (ARM64 Unofficial)";
      comment = "Unofficial ARM64 Android Studio repack for NixOS";
      exec = "android-studio %f";
      icon = "android-studio";
      terminal = false;
      categories = [
        "Development"
        "IDE"
      ];
      startupWMClass = "jetbrains-studio";
    })
  ];

  # we unpack each part manually in buildPhase
  dontUnpack = true;

  nativeBuildInputs = [
    autoPatchelfHook
    addDriverRunpath
    makeWrapper
    pigz
    xz
    coreutils
    findutils
    gnused
    bash
    copyDesktopItems
  ];

  buildInputs = [
    zlib
    glib
    openssl
    icu
    sqlite
    krb5
    xz

    freetype
    fontconfig
    cairo
    pango
    harfbuzz
    libpng
    libjpeg

    libx11
    libxext
    libxrender
    libxtst
    libxi
    libxfixes
    libxcursor
    libxrandr
    libxcomposite
    libxdamage
    libxcb
    xcbutil
    xcbutilwm
    xcbutilimage
    xcbutilkeysyms
    xcbutilrenderutil
    libxkbcommon

    wayland

    libGL
    libGLU
    mesa
    libdrm
    expat

    gtk3
    at-spi2-atk
    at-spi2-core
    dbus

    nss
    nspr

    alsa-lib
    libpulseaudio
    cups
    udev
    libsecret
  ];
  buildPhase = ''
    runHook preBuild

    AS_ROOT="$TMPDIR/android-studio"
    mkdir -p "$AS_ROOT"

    echo "Unpacking Android Studio core…"
    pigz -d -c ${androidStudioSrc} | tar --no-same-owner -C "$TMPDIR" -x -f - \
      --exclude 'android-studio/jbr/*' \
      --exclude 'android-studio/lib/jna/*' \
      --exclude 'android-studio/lib/native/*' \
      --exclude 'android-studio/lib/pty4j/*'

    echo "Merging IntelliJ aarch64 files…"
    pigz -d -c ${ideaSrc} | tar --no-same-owner -C "$AS_ROOT" -x -f - \
      --wildcards \
      '*/bin/fsnotifier' \
      '*/bin/restarter' \
      '*/lib/jna' \
      '*/lib/native' \
      '*/lib/pty4j' \
      '*/lib/skiko-awt-runtime-all' \
      --strip-components=1

    echo "Unpacking JBR…"
    mkdir -p "$AS_ROOT/jbr"
    pigz -d -c ${jbrSrc} | tar --no-same-owner -C "$AS_ROOT/jbr" -x -f - \
      --strip-components=1

    # Patch amd64 -> aarch64 references
    echo "Patching arch references…"
    # rename the broken x86-only launcher so it is never accidentally invoked...
    mv "$AS_ROOT/bin/studio" "$AS_ROOT/bin/studio.x86_do_not_use" 2>/dev/null || true
    find "$AS_ROOT/bin" -name '*.sh' -exec sed -i 's/amd64/aarch64/g' {} +
    sed -i 's/amd64/aarch64/g' "$AS_ROOT/product-info.json"

    # Android SDK
    echo "Unpacking Android SDK…"
    mkdir -p "$TMPDIR/sdk"
    xz -T0 -d -c ${sdkSrc} | tar --no-same-owner -C "$TMPDIR/sdk" -x -f - \
      --strip-components=1

    # Android NDk
    echo "Unpacking Android NDK…"
    mkdir -p "$TMPDIR/ndk"
    xz -T0 -d -c ${ndkSrc} | tar --no-same-owner -C "$TMPDIR/ndk" -x -f -
    mv "$TMPDIR/ndk/android-ndk-${ndkVersion}" "$TMPDIR/ndk/${ndkBuildNumber}"

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/lib/android-studio"
    cp -a "$TMPDIR/android-studio/." "$out/lib/android-studio/"

    mkdir -p "$out/lib/android-sdk"
    cp -a "$TMPDIR/sdk/." "$out/lib/android-sdk/"

    mkdir -p "$out/lib/android-ndk"
    cp -a "$TMPDIR/ndk/." "$out/lib/android-ndk/"

    # wrapper script (that will get wrapped AGAIN below)
    mkdir -p "$out/bin"
    makeWrapper "$out/lib/android-studio/bin/studio.sh" "$out/bin/android-studio-non-fhs" \
      --set   ANDROID_HOME      "$out/lib/android-sdk" \
      --set   ANDROID_SDK_ROOT  "$out/lib/android-sdk" \
      --set   ANDROID_NDK_HOME  "$out/lib/android-ndk/${ndkBuildNumber}" \
      --set   STUDIO_JDK        "$out/lib/android-studio/jbr" \
      --set   JAVA_HOME         "$out/lib/android-studio/jbr" \
      --prefix LD_LIBRARY_PATH : "$out/lib/android-studio/jbr/lib/server" \
      --prefix LD_LIBRARY_PATH : "$out/lib/android-studio/jbr/lib" \
      --prefix LD_LIBRARY_PATH : "${
        lib.makeLibraryPath [
          zlib
          glib
          nss
          nspr
          freetype
          fontconfig
          libGL
          mesa
          libdrm
          expat
          libx11
          libxext
          libxrender
          libxtst
          libxi
          libxfixes
          libxcursor
          libxrandr
          libxcomposite
          libxdamage
          libxcb
          libxkbcommon
          wayland
          gtk3
          at-spi2-atk
          at-spi2-core
          dbus
          cairo
          pango
          harfbuzz
          libpng
          libjpeg
          alsa-lib
          libpulseaudio
          cups
          udev
          libsecret
          krb5
          openssl
          icu
          sqlite
          xz
        ]
      }"

    # wrap it AGAIN in an FHS env
    ln -s ${entry}/bin/android-studio $out/bin/android-studio

    mkdir -p "$out/share/icons/hicolor/128x128/apps"
    ln -s \
      "$out/lib/android-studio/bin/studio.png" \
      "$out/share/icons/hicolor/128x128/apps/android-studio.png"

    runHook postInstall
  '';

  appendRunpaths = [
    "$ORIGIN/../lib/server"
    "$ORIGIN/../lib"
    "$ORIGIN/../../lib/server"
    "$ORIGIN/../../lib"
  ];

  autoPatchelfIgnoreMissingDeps = [
    "libsaproc.so"
    "libattach.so"
    "libdt_socket.so"
    "libhprof.so"
    "libjdwp.so"
    "libnpt.so"
    "libinstrument.so"
    "libj2pkcs11.so"
    "libsunec.so"
    "libskiko-linux-x64.so"
    "libvulkan.so.1"
    "libvulkan.so"
  ];

  meta = with lib; {
    description = "Unofficial Android Studio for aarch64 Linux";
    homepage = "https://developer.android.com/studio";
    license = licenses.asl20; # IDE core; JBR is GPLv2+CE?
    platforms = [ "aarch64-linux" ];
    maintainers = [ ];
    sourceProvenance = with sourceTypes; [ binaryNativeCode ];
  };
}
