## Notes

Thanks to halpz and the [re3](https://github.com/halpz/re3) project, [Nosro1](https://github.com/nosro1/re3) for porting it, and Orson for the original PortMaster port.

The Vulkan renderer is [librw-vulkan](https://github.com/Polarrrris/librw-vulkan). On devices with a Vulkan driver the game uses it (`re3_vk`), otherwise it falls back to OpenGL ES (`re3`). With Vulkan the game logic runs at 30 Hz and the frames in between are interpolated, up to the screen's refresh rate; the OpenGL builds are locked to 30 fps. On the R36S it runs at 60 fps instead of about 23. The first launch is slower while shaders and textures are cached in `ports/gta3/vkcache`.

On a handheld with two built-in panels and a Vulkan driver, the second one shows the map and the weapons and turns the camera by touch.

## Installation

1. Copy the image of your own American PS2 disc (SLUS-20062) into `roms/ports/gta3/`: an `.iso` (4.6 GB) or a `.chd` (about 0.7 GB), with any file name. A FAT32 card can only take the `.chd`, its files can't be larger than 4 GB.
2. Start "Grand Theft Auto 3" from Ports. The first start makes the game's files from the image, which takes some minutes and needs 1.2 GB more. Then the game starts, and you can delete the image.

If the card has no room for both, run `ps2import DISC.iso NEW_FOLDER` of [re3-Vulkan](https://github.com/Polarrrris/re3-Vulkan#readme) on a Linux PC and copy the contents of the folder it makes into `gta3/`.

**With the PC version:** instead of step 1, copy all files of the classic version (2002, not the Definitive Edition) into `gta3/`.

The PS2 version needs the Vulkan build.

If needed, readjust analog sticks sensitivity/deadzone by changing
[Left,Right]StickSens[X,Y] or [Left,Right]StickDeadzone values in re3.ini.
