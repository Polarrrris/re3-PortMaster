#!/bin/bash
# Built from https://github.com/nosro1/re3 (branch sdl2)
# re3_vk: librw with a Vulkan renderer, https://github.com/Polarrrris/librw-vulkan

XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}

if [ -d "/opt/system/Tools/PortMaster/" ]; then
  controlfolder="/opt/system/Tools/PortMaster"
elif [ -d "/opt/tools/PortMaster/" ]; then
  controlfolder="/opt/tools/PortMaster"
elif [ -d "$XDG_DATA_HOME/PortMaster/" ]; then
  controlfolder="$XDG_DATA_HOME/PortMaster"
else
  controlfolder="/roms/ports/PortMaster"
fi

source $controlfolder/control.txt
[ -f "${controlfolder}/mod_${CFW_NAME}.txt" ] && source "${controlfolder}/mod_${CFW_NAME}.txt"
get_controls

GAMEDIR="/$directory/ports/gta3"
cd "$GAMEDIR"

> "$GAMEDIR/log.txt" && exec > >(tee "$GAMEDIR/log.txt") 2>&1

# No game files yet: they are made from the player's PS2 disc, an .iso or .chd in this folder (the PC version's can be copied here instead)
if [ ! -d "$GAMEDIR/data" ]; then
  source "$GAMEDIR/disc.sh"
  DISC_ID=SLUS_200.62 DISC_MB=900 DISC_TO="$GAMEDIR" DISC_LAST=data
  disc_make() {
    [ -d "$GAMEDIR/re3-data" ] || { echo "Files of this port are missing, install it again."; return 1; }
    "$GAMEDIR/ps2import" "$1" "$2" "$GAMEDIR/re3-data"
  }
  disc_import || { pm_finish; exit 1; }
fi

# settings: this port's own at first. ps2import (the PS2 version's data) leaves a re3.ini with nothing but [PS2], which turns
# PS2 Graphics on: too heavy for many handhelds, so it starts off here. The menu's choice stays
if ! grep -qs '^\[Bindings\]' re3.ini; then
  grep -qs '^\[PS2\]' re3.ini && touch ps2data.txt && sed -i 's/^Graphics=.*/Graphics=0/' re3.ini
  { cat re3.ini.default; echo; cat re3.ini 2>/dev/null; } > re3.ini.new
  mv re3.ini.new re3.ini
fi

# re3 files overwrite some of the game's, so they are installed after the game files. ps2import has put them in already
if [ -d "$GAMEDIR/re3-data" ]; then
  { [ -f ps2data.txt ] || cp -rf "$GAMEDIR/re3-data"/* "$GAMEDIR"; } && rm -rf "$GAMEDIR/re3-data"
fi

chmod +x re3 re3_gl re3_vk
$ESUDO chmod 666 /dev/uinput
export SDL_GAMECONTROLLERCONFIG="$sdl_controllerconfig"

if glxinfo 2>/dev/null | grep -q "OpenGL version string"; then
  sed -i "/JoystickName/c\JoystickName = $(cat /sys/class/input/js0/device/name)" re3.ini
  sed -i 's/^FrameLimiter=.*/FrameLimiter=1/' re3.ini  # 30 fps
  $GPTOKEYB "re3_gl" &
  pm_platform_helper "$GAMEDIR/re3_gl"
  ./re3_gl
  pm_finish
  exit
fi

export LD_LIBRARY_PATH="$GAMEDIR/libs:$LD_LIBRARY_PATH"

# Vulkan: 30 Hz game logic, paced by vsync. The menu's Frame Rate (FrameLimiter, FrameRateCap) stays as chosen.
VS=$(sed -n 's/^VSync=//p' re3.ini)
sed -i 's/^VSync=.*/VSync=1/' re3.ini

# Two built-in panels: the map, the weapons and a touch camera on the second one. A television doesn't count
PANELS=0
for panel in /sys/class/drm/card*-{DSI,eDP,LVDS,DPI}-*/status; do
  [ "$(cat "$panel" 2>/dev/null)" = connected ] && PANELS=$((PANELS + 1))
done
[ $PANELS -ge 2 ] && export RW_VK_SECOND_SCREEN=${RW_VK_SECOND_SCREEN:-1}

$GPTOKEYB "re3_vk" &
pm_platform_helper "$GAMEDIR/re3_vk"
START=$SECONDS
./re3_vk
# no usable Vulkan driver: re3_vk fails at startup, fall back to OpenGL ES
if [ $? -ne 0 ] && [ $((SECONDS - START)) -lt 10 ]; then
  pm_gptokeyb_finish
  sed -i -e "s/^FrameLimiter=.*/FrameLimiter=1/" -e "s/^VSync=.*/VSync=$VS/" re3.ini
  $GPTOKEYB "re3" &
  ./re3
fi

pm_finish
