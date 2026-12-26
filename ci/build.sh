#!/usr/bin/env bash
# build.sh SOURCES OUT: builds re3_vk on aarch64 Debian 13 (the packages of packages.txt) and packs OUT/gta3.zip. The other
# programs, their libraries and re3-data are those of the official port, out of release v1.5.
# SOURCES holds the checkouts of re3-Vulkan and PortMaster-Ports. Used by .github/workflows/build.yml.
set -euo pipefail
here=$(cd "$(dirname "$0")/.." && pwd)
sources=$(realpath "$1") out=$(realpath "$2")
export PORTS=$sources/PortMaster-Ports JOBS; JOBS=$(nproc)
# The compiler of the releases, with the same flags: the PC game's, nothing for one processor
CC=clang CXX=clang++ "$sources/re3-Vulkan/build.sh" "$PWD/build" ON
program=$PWD/build/build/src/re3 import=$PWD/build/source/utils/ps2import/ps2import.cpp
# The second screen is only in this port: added to the tested sources, then built again
source=$PWD/build/source
git -C "$source" apply "$here/ci/second-screen.patch"
git -C "$source/vendor/librw" apply "$here/ci/librw-second-screen.patch"
cmake "$PWD/build/build"
cmake --build "$PWD/build/build" --parallel "$JOBS" --target re3
"$PORTS/tools/check-program.sh" "$program"
strip -o "$out/re3_vk" "$program"
curl -fsSL -o last.zip https://github.com/Polarrrris/re3-PortMaster/releases/download/v1.5/gta3.zip
echo "8f12472b1c9c473817c241516632e614695100480352602622beef94d74ad172  last.zip" | sha256sum -c -
CXX=g++ "$here/pack.sh" last.zip "$import" "$out/re3_vk"
rm "$out/re3_vk"; mv "$here/gta3.zip" "$out/"
