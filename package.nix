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
  # Where the game is kept, e.g. "$HOME/Games/LightFromAbove".
  # null: ~/.local/share/light-from-above
, gameFolder ? null
}:

let
  wrapperArgs = [
    "--set" "LIGHTFROMABOVE_PACKAGED" "1"
    "--prefix" "PATH" ":" (lib.makeBinPath [
      winePackage coreutils findutils gnugrep gnused libnotify p7zip util-linux xdotool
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
    fileset = lib.fileset.unions [ ./light-from-above ./icon.png ./bars.c ./cover.c ];
  };

  nativeBuildInputs = [ makeWrapper copyDesktopItems ];
  buildInputs = [ libx11 libxrandr ];
  dontConfigure = true;
  buildPhase = ''
    runHook preBuild
    $CC -O2 -Wall -Wextra -o bars bars.c -lX11
    $CC -O2 -Wall -Wextra -o cover cover.c -lX11 -lXrandr
    runHook postBuild
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "light-from-above";
      desktopName = "Light from Above";
      comment = "The test version of a game that was never finished";
      exec = "light-from-above";
      icon = "light-from-above";
      categories = [ "Game" ];
      startupWMClass = "lfa-91.exe";
    })
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 light-from-above $out/bin/light-from-above
    install -Dm644 icon.png $out/share/icons/hicolor/256x256/apps/light-from-above.png
    install -Dm755 bars $out/libexec/light-from-above/bars
    install -Dm755 cover $out/libexec/light-from-above/cover
    runHook postInstall
  '';

  postFixup = ''
    wrapProgram $out/bin/light-from-above ${lib.escapeShellArgs wrapperArgs} --set LIGHTFROMABOVE_BARS $out/libexec/light-from-above/bars --set LIGHTFROMABOVE_COVER $out/libexec/light-from-above/cover
  '';

  meta = {
    description = "Setup and launcher for Light from Above (2006) with Wine; the game itself is not included";
    homepage = "https://github.com/KaleniG/light-from-above";
    license = lib.licenses.mit;
    mainProgram = "light-from-above";
    platforms = [ "x86_64-linux" ];
  };
}
