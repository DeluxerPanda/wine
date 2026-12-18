
# Wine fork for running FiveM on Linux (unofficial)

Unofficial fork of Wine with three small changes that let the official FiveM
client start and play on Linux. It is not an official Wine build.

Based on Wine master at `20985bcfce5` (12.0-rc2 plus 56 commits).
Tested with FiveM build 3258 on an AMD RX 9070 XT, Mesa <version>,
DXVK 3.2.1 (from Proton Experimental), with `CitizenFX_NoTenUI=1`.
Tested by joining one server running with `svadhesive` removed from `fx-server/alpine/opt/cfx-server/components.json`

## Changes
- `ntdll`: export `_fltused` as writable data (FiveM writes to the memory
  before it) and split `RtlLookupFunctionTable` into a helper named
  `RtlpxLookupFunctionTable`, which FiveM locates by scanning for a single call.
- `win32u`: keep the NT handle of imported Vulkan memory, so DXVK can export
  CEF shared textures. Based on a patch by Stella Reine from the
  GE-Proton FiveM fork, adapted to this tree.

## Known issues
- `winedmo_create_wmv_decoder` is unimplemented in my build (probably built
  without FFmpeg), so some video may not play.
- Not tested on other GPUs, Wine versions or FiveM builds.

## Build

### 1. Install dependencies
You need mingw-w64, Vulkan headers, FFmpeg development headers (optional)
and the usual Wine build dependencies. Package names depend on your distro:

**Arch**

    sudo pacman -S --needed base-devel git mingw-w64-gcc vulkan-headers ffmpeg \
      gstreamer gst-plugins-base-libs freetype2 fontconfig gnutls alsa-lib libpulse \
      sdl2 libunwind wayland libxkbcommon libx11 libxext libxrandr libxi libxcursor \
      libxcomposite libxinerama libxfixes libxrender

`configure` prints a warning at the end for anything it could not find, so
check its output (and install what is missing) before running `make`.

### 2. Get the source and build

    mkdir -p $HOME/Games/FiveM 
    cd $HOME/Games/FiveM
    git clone -b fivem-linux https://github.com/DeluxerPanda/wine.git
    mkdir build && cd build
    ../wine/configure --enable-win64
    make -j$(nproc)

## Run

**1.** Make sure you own GTA V on Steam. Launch the game at least once and play for a few minutes to verify that it works correctly. This allows Proton to install the Rockstar Games Launcher and gives you the opportunity to sign in to your Rockstar account. Once everything is set up, quit the game.

**2.** Copy the prefix (do not run on the original):
```
cp -a $HOME/.local/share/Steam/steamapps/compatdata/271590/pfx $HOME/Games/FiveM/pfx-fivem
```

**3.** Copy Proton Experimental's DXVK DLLs (`d3d11`, `dxgi`, `d3d10core`, `d3d9`)
from `.../Proton - Experimental/files/lib/wine/dxvk/x86_64-windows/` into
`/home/YOURNAME/Games/FiveM/pfx-fivem/drive_c/windows/system32/`.

```
cp "$HOME/.local/share/Steam/steamapps/common/Proton - Experimental/files/lib/wine/dxvk/x86_64-windows/"{d3d11,dxgi,d3d10core,d3d9}.dll "$HOME/Games/FiveM/pfx-fivem/drive_c/windows/system32/"
```
**4.**
Make a folder that you gonna put FiveM client in
```
mkdir -p $HOME/Games/FiveM/client
```

**5.** Download and place the official FiveM client in `/home/YOURNAME/Games/FiveM/client/`
[FiveM client download](https://fivem.net/) 

**6.**  run FiveM (You might experience a crash at the start when logging into the Rockstar Launcher just re-run this):
```
    cd $HOME/Games/FiveM/build
    WINEPREFIX=$HOME/Games/FiveM/pfx-fivem ./server/wineserver -k
    WINEPREFIX=$HOME/Games/FiveM/pfx-fivem \
    WINEDLLOVERRIDES="dxgi,d3d11,d3d10core,d3d9=n,b" \
    CitizenFX_NoTenUI=1 \
    ./wine $HOME/Games/FiveM/client/FiveM.exe
```

FiveM normally finds your GTA V install by itself. If it does not, tell it
where the game is
```
Z:\home\YOURNAME\.local\share\Steam\steamapps\common\Grand Theft Auto V\GTA5.exe
```

Replace `YOURNAME` with your actual Linux username

# EXTRA
If you want to launch FiveM via the Start menu (only tested on KDE) do this

```
chmod +x $HOME/Games/FiveM/wine/Desktop_Entry/start-fivem.sh
```

```
cat > $HOME/.local/share/applications/fivem-wine.desktop <<EOF
[Desktop Entry]
Type=Application
Name=FiveM (Wine)
Exec=$HOME/Games/FiveM/wine/Desktop_Entry/start-fivem.sh %u
Icon=$HOME/Games/FiveM/wine/Desktop_Entry/FiveM-icon.ico
Terminal=false
Categories=Game;
MimeType=x-scheme-handler/fivem;
EOF
```
## Now, you can add FiveM to Steam if you want!

**1.** Open Steam and navigate to your **Library**.

**2.** Click **Add a Game** in the bottom-left corner, then select **Add a Non-Steam Game**. You should see **FiveM (Wine)** in the list. Select it and click **Add Selected Programs**.

**3.** Head back to your Library, click **Play**, and enjoy! :D
