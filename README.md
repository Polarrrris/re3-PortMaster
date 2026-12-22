# re3-vulkan

re3 (GTA III, from [nosro1/re3](https://github.com/nosro1/re3) branch `sdl2`) built with the
librw Vulkan backend from [librw-vulkan](https://github.com/Polarrrris/librw-vulkan), packaged as a
PortMaster port. Tested on the R36S (Mali-G31, dArkOS): about 23 fps with OpenGL ES, 60 fps with Vulkan.

No game data is included. You need the files of the classic PC version (2002, not the Definitive Edition, 2021).

## Install

1. Download `gta3.zip` from [Releases](../../releases) and unzip it into `roms/ports/`.
2. Copy all files from the original game into `roms/ports/gta3/`.
3. Start "Grand Theft Auto 3" from Ports.

The package is the official PortMaster port
([PortMaster-MV-New `ports/gta3`](https://github.com/PortsMaster-MV/PortMaster-MV-New/tree/main/ports/gta3))
with these changes:

- `gta3/re3_vk` is the Vulkan build. The official `re3` (OpenGL ES) and `re3_gl` (desktop GL) stay.
- The launcher runs `re3_vk` with vsync. The game logic stays at 30 Hz and the frames in between are
  interpolated, up to the screen's refresh rate (60 Hz on the R36S). Cutscenes, menus and replays are not
  interpolated. If `re3_vk` can't start (no Vulkan driver, or glibc older than 2.38), it falls back to `re3`.
  Devices with desktop GL use `re3_gl`, as before. Both OpenGL builds are locked to 30 fps.
- `gta3/licenses/` holds the licenses of the libraries built into `re3_vk`.

The first launch builds the Vulkan pipeline and texture caches in `gta3/vkcache`, so the first minutes
stutter more.

`port/` has the port's files in the PortMaster repository layout. The game binaries and `re3-data` are only
in the release zip.

## Build from source

The source of `re3_vk` is the patch in [re3-Vulkan](https://github.com/Polarrrris/re3-Vulkan). It has everything:
the Vulkan backend, the interpolation and the fixes. This repository only holds the port's files.
Follow the guide there for a PC build. For aarch64, run its `build.sh` once to get the patched `source/`
directory, then cross-compile that with a toolchain file and a Debian 13 sysroot (SDL2, Vulkan, OpenAL, mpg123):

```sh
cmake -S source -B build-a64 -DCMAKE_TOOLCHAIN_FILE=/path/to/aarch64.cmake -DCMAKE_BUILD_TYPE=RelWithDebInfo \
  -DCMAKE_C_FLAGS="-fno-strict-aliasing -fwrapv" \
  -DCMAKE_CXX_FLAGS="-fno-strict-aliasing -fwrapv -fno-delete-null-pointer-checks" \
  -DLIBRW_PLATFORM=GL3 -DLIBRW_GL3_GFXLIB=SDL2 -DLIBRW_GL3_VULKAN=ON \
  -DLIBRW_TOOLS=OFF -DLIBRW_INSTALL=OFF -DRE3_INSTALL=OFF -DRE3_FIXED30=ON
cmake --build build-a64 -j --target re3
```

The `-f` flags are needed with newer compilers, or the game scripts break.
