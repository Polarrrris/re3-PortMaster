#!/bin/bash
# pack.sh LAST.zip PS2IMPORT.cpp [PROGRAM]: gta3.zip for a release, from the last release's gta3.zip, with the files of port/ and
# the import tool of re3-Vulkan (utils/ps2import/ps2import.cpp). PROGRAM: a new re3_vk, stripped.
# PORTS (default: beside this repository) is a checkout of https://github.com/Polarrrris/PortMaster-Ports
set -e
here=$(cd "$(dirname "$0")" && pwd)
last=$(realpath "$1") import=$(realpath "$2") program=${3:+$(realpath "$3")}
stage=$(mktemp -d)
unzip -q "$last" -d "$stage"
cp "$here/port/Grand Theft Auto 3.sh" "$stage/"
cp -r "$here/port/gta3/." "$stage/gta3/"
cp "$here"/port/{port.json,gameinfo.xml,screenshot.jpg,cover.png} "$stage/gta3/"
cp "$here/port/README.md" "$stage/gta3/gta3.md"
[ -z "$program" ] || cp "$program" "$stage/gta3/re3_vk"
"${PORTS:-$here/../PortMaster-Ports}/disc/add.sh" "$stage/gta3" "$import"
rm -f "$here/gta3.zip"
(cd "$stage" && zip -qr9 -X "$here/gta3.zip" .)
rm -r "$stage"
ls -l "$here/gta3.zip"
