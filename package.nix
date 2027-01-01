{ lib
, stdenv
, makeWrapper
, makeDesktopItem
, copyDesktopItems
, winePackages
  # Not called "wine", or callPackage would fill in the stable 11.0.
, winePackage ? (if lib.versionAtLeast winePackages.stable.version "11.21" then winePackages.stable else winePackages.unstable)
, coreutils
, findutils
, gnugrep
, gnused
, libx11
, libxrandr
, libnotify
, p7zip
, util-linux
, xdotool
, xwayland
, zenity
, libxext
, pkgsCross
, bash
, iproute2
  # Where the game is kept, e.g. "$HOME/Games/LightFromAbove".
  # null: ~/.local/share/light-from-above
, gameFolder ? null
}:

let
  # A small Windows program that looks where the fields and lists of the game are
  controls = (pkgsCross.mingw-msvcrt-i686 or pkgsCross.mingw32).stdenv.mkDerivation {
    name = "light-from-above-controls";
    src = ./controls;
    buildPhase = "$CC -O2 -Wall -Wextra -static -o controls.exe controls.c";
    installPhase = "install -Dm644 -t $out controls.exe";
  };

  wrapperArgs = [
    "--set" "LIGHTFROMABOVE_PACKAGED" "1"
    "--prefix" "PATH" ":" (lib.makeBinPath [
      winePackage coreutils findutils gnugrep gnused libnotify p7zip util-linux xdotool xwayland zenity bash iproute2
    ])
  ] ++ lib.optionals (gameFolder != null) [
    # Double quotes, so that $HOME in it works.
    "--run" ''export LIGHTFROMABOVE_DIR="''${LIGHTFROMABOVE_DIR:-${gameFolder}}"''
  ];
in
stdenv.mkDerivation {
  pname = "light-from-above";
  version = "1.0.0";

  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [ ./light-from-above ./icon.png ./bars.c ./frame.c ./cover.c ./fit.c ./controls ];
  };

  nativeBuildInputs = [ makeWrapper copyDesktopItems ];
  buildInputs = [ libx11 libxext libxrandr ];
  dontConfigure = true;
  buildPhase = ''
    runHook preBuild
    $CC -O2 -Wall -Wextra -o bars bars.c -lX11
    $CC -O2 -Wall -Wextra -shared -fPIC -o frame.so frame.c -ldl
    $CC -O2 -Wall -Wextra -shared -fPIC -o fit.so fit.c -ldl
    $CC -O2 -Wall -Wextra -o cover cover.c -lX11 -lXrandr
    $CC -O2 -Wall -Wextra -o holes controls/holes.c -lX11 -lXext
    runHook postBuild
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "light-from-above";
      desktopName = "Light from Above";
      comment = "An online role-playing game about faith that was never finished";
      exec = "light-from-above choose";
      icon = "light-from-above";
      categories = [ "Game" ];
      startupWMClass = "lfa-91.exe";
      actions.full = { name = "Play in Full Screen"; exec = "light-from-above play"; };
      actions.window = { name = "Play in a Small Window"; exec = "light-from-above window"; };
    })
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 light-from-above $out/bin/light-from-above
    install -Dm644 icon.png $out/share/icons/hicolor/256x256/apps/light-from-above.png
    install -Dm755 bars $out/libexec/light-from-above/bars
    install -Dm755 frame.so $out/libexec/light-from-above/frame.so
    install -Dm755 fit.so $out/libexec/light-from-above/fit.so
    install -Dm755 cover $out/libexec/light-from-above/cover
    install -Dm755 holes $out/libexec/light-from-above/holes
    runHook postInstall
  '';

  postFixup = ''
    wrapProgram $out/bin/light-from-above ${lib.escapeShellArgs wrapperArgs} --set LIGHTFROMABOVE_BARS $out/libexec/light-from-above/bars --set LIGHTFROMABOVE_FRAME $out/libexec/light-from-above/frame.so --set LIGHTFROMABOVE_FIT $out/libexec/light-from-above/fit.so --set LIGHTFROMABOVE_COVER $out/libexec/light-from-above/cover --set LIGHTFROMABOVE_CONTROLS ${controls}/controls.exe --set LIGHTFROMABOVE_HOLES $out/libexec/light-from-above/holes
  '';

  meta = {
    description = "Setup and launcher for Light from Above (2006) with Wine; the game itself is not included";
    homepage = "https://github.com/KaleniG/light-from-above";
    license = lib.licenses.mit;
    mainProgram = "light-from-above";
    platforms = [ "x86_64-linux" ];
  };
}
