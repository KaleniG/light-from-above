<p align="center"><img src="icon.png" width="128" alt=""></p>

<h1 align="center">Light from Above</h1>

*Light from Above* (2006) by Scott Cawthon is the test version (beta 3) of an online role-playing
game about faith that was never finished. Its server is gone; this starts one on your own PC, so
that you can play it alone. This runs the Windows version on Linux with Wine.

- [What you need](#what-you-need)
- [NixOS](#nixos) · [Debian, Ubuntu, Mint](#debian-ubuntu-mint) · [Fedora](#fedora) ·
  [Arch](#arch) · [Other Linux](#other-linux) · [Windows](#windows) · [macOS](#macos)
- [Playing](#playing)
- [How it works](#how-it-works)
- [If something doesn't work](#if-something-doesnt-work)
- [Licenses](#licenses)

## What you need

The game itself, `Light from Above.7z`. It is not in the git repository; the zip version of this
project has it, unpacked, in the folder `Game`.

It also needs `server.exe`, which is not in `Light from Above.7z`. It is the same file in all other
online games by Scott Cawthon, for example *Moon Minions* or *Flannville 2*; put it next to `Light
from Above.7z`. The zip version has it already.

| File | SHA-256 |
| --- | --- |
| `lfa-91.exe` | `0058a5783b5cfb0c38ad6886a4b8829df6dcb9bb812cbe1d865a5650b0eaafad` |
| `Cncs232.dll` | `e4ac9d0a652ffc4e13c204ef57205a52f1e0f1814fd3de9f0f1b5a610695df86` |
| `server.exe` | `a7e2c34b6a4154e37f880de13e77071567e58229e97319eae32f3fa52685bac0` |

Also about 0.4 GB of disk space.

## NixOS

To just try it, without installing anything on your system (needs flakes turned on):

```sh
nix run github:KaleniG/light-from-above -- install ~/Downloads/"Light from Above.7z"
nix run github:KaleniG/light-from-above
```

To install it, add the flake and turn it on:

```nix
# flake.nix
inputs.light-from-above = {
  url = "github:KaleniG/light-from-above";
  inputs.nixpkgs.follows = "nixpkgs";
};
```

```nix
# NixOS configuration
imports = [ inputs.light-from-above.nixosModules.default ];
programs.light-from-above.enable = true;
hardware.graphics.enable32Bit = true;  # the game is a 32-bit program
```

or, with Home Manager:

```nix
imports = [ inputs.light-from-above.homeManagerModules.default ];
programs.light-from-above.enable = true;
```

Rebuild, then install the game itself once:

```sh
light-from-above install ~/Downloads/"Light from Above.7z"
```

After that, *Light from Above* is in your app menu.

From the zip, without GitHub: `url = "path:/where/you/unpacked/it";`, or `nix run path:. -- install`
and then `nix run path:.` in the unpacked folder.

Options, with their defaults:

```nix
programs.light-from-above = {
  gameFolder = null;  # where the game goes; e.g. "$HOME/Games/LightFromAbove"
                      # null: ~/.local/share/light-from-above
  package = …;        # the launcher itself
};
```

There is also `overlays.default`, which adds `pkgs.light-from-above`.

## Debian, Ubuntu, Mint

```sh
sudo dpkg --add-architecture i386 && sudo apt update
sudo apt install wine wine32:i386 7zip xdotool gcc libx11-dev xwayland gcc-mingw-w64-i686 libxext-dev libxrandr-dev zenity iproute2
```

Then, in the folder with this README:

```sh
./light-from-above install    # with the file or a folder behind it, if it is somewhere else
./light-from-above menu       # adds it to your app menu
./light-from-above            # starts it
```

## Fedora

```sh
sudo dnf install wine 7zip xdotool gcc libX11-devel xorg-x11-server-Xwayland mingw32-gcc libXext-devel libXrandr-devel zenity iproute
```

Then the same three commands as for [Debian](#debian-ubuntu-mint).

## Arch

```sh
sudo pacman -S wine 7zip xdotool gcc libx11 xorg-xwayland mingw-w64-gcc libxext libxrandr zenity iproute2
```

Then the same three commands as for [Debian](#debian-ubuntu-mint).

## Other Linux

Install Wine 10 or newer with support for 32-bit programs, and `7z` (or `bsdtar`) for the archive,
`xdotool`, `gcc` with the headers of X11, `Xwayland`, `zenity`, `i686-w64-mingw32-gcc`, `ip`
(iproute2). Then use the same three commands as for [Debian](#debian-ubuntu-mint).

## Windows

The script isn't for it. Unpack the file and start `lfa-91.exe`. Not tested here.

## macOS

[CrossOver](https://www.codeweavers.com/crossover) may run it, with the same steps as on Windows.
Not tested here.

## Playing

Press Enter on the first page, then click *start game*. *connect* and *new journey* create a player,
and *continue journey* starts: answer some questions, choose a name, save, *Done*, and *Join* an
area. On the map, choose where to go and click *Done*. The enemies come by themselves. Escape or Alt
+ F4 leaves the game.

**Full screen or a small window:** the game asks when it starts. To skip the question, right-click
the game in the app menu, or run `light-from-above play` or `light-from-above window`. The window is
exactly as large as the game's picture, 640x480 points; for another size, put it behind, for example
`light-from-above window 1280x960`. The window needs a desktop with Wayland.

All commands:

```
light-from-above                  start the game; asks whether to use full screen or a window
light-from-above play             start it in full screen
light-from-above window [SIZE]    start it in a window, 640x480 if you don't say how large
light-from-above                  play alone, with a server of its own
light-from-above install [FILE]   set everything up
light-from-above menu             add the game to the app menu (not needed on NixOS)
light-from-above status           show what is installed where
```

Everything, also your progress, is in `~/.local/share/light-from-above`; to keep it somewhere else,
set `LIGHTFROMABOVE_DIR` to that folder, or `gameFolder` on [NixOS](#nixos). To remove everything,
delete that folder and, if you used `menu`, also
`~/.local/share/applications/light-from-above.desktop` and
`~/.local/share/icons/hicolor/256x256/apps/light-from-above.png`.

## How it works

The game gets a Wine folder of its own. It is not changed in any way.

**Full screen.** The game switches the screen to a small resolution. With Wine's setting
`EmulateModeset`, Wine enlarges the picture instead, and the real screen stays as it is.

**The server.** The game was made to be played over the internet, at `scottgames.no-ip.info`, and
nobody is there any more. But all online games by Scott Cawthon used the same server program, and it
works for this one, too. So the script starts both in a network of their own (`unshare`), in which
your PC has that name. The game first asks its server for the number of the current version, in a
file `ver.imi`, and only goes on if that is its own, 3; the script writes that file. Nothing leaves
your PC, and there are no other players. Some systems don't allow such networks for everybody, for
example Ubuntu since 24.04; there, the game starts without a server and stays at its first page.

**Fields and lists.** The name, the chat and the lists are ordinary fields of Windows, and Wine
draws the picture of the game above them: you would not see them. `controls/controls.c`, a small
Windows program, looks where they are, and `controls/holes.c` cuts holes into the picture there.
That only works in an X server with the shape of the picture. So on a desktop with Wayland, the game
gets one of its own (`Xwayland`) also in full screen, just as large as the picture, and the desktop
enlarges all of it. `fit.c` sees to it that it keeps its shape. For a larger window, `frame.c` tells
`Xwayland` to have it enlarged, too.

**The black bars.** White pieces of the game's window can stay beside the picture. `bars.c`, a small
program, paints them black a few times while the game starts.

**The small window.** The game itself only knows full screen. For the window, it gets an X server of
its own (`Xwayland`), which is that window: the game fills its screen as always, and that is just
the window. `frame.c` gives the window the name and icon of the game, and keeps its size.

**While it starts,** the game shows a small window and white areas before its picture. `cover.c`, a
small program, keeps the screen black until the picture is there.

Tested in December 2026 with Wine 11.21 on NixOS with GNOME. The other systems are not tested.

## If something doesn't work

- **"the game is already open", but it isn't:** something of Wine is still running;
  `WINEPREFIX=~/.local/share/light-from-above/wine wineserver -k` ends it.
- **To see what Wine says:** start it from a terminal with `WINEDEBUG=` in front; the messages are then
  in `wine.log` in the game's folder.

## Licenses

- The script, the Nix files and this text: [MIT](LICENSE).
- The game and its pictures, including the one in `icon.png`: © Scott Cawthon. This project has nothing to do
  with them. Please don't upload the game here or ask for it in the issues.

`./make-zip "Light from Above.7z"` packs this project together with the game into a zip in `dist/`, or in the
folder you name behind it, for your own computers (needs `zip` and `7z`).
