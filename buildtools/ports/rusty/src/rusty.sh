#!/bin/bash
set -e

XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}

if [ -d "/opt/system/Tools/PortMaster/" ]; then
    controlfolder="/opt/system/Tools/PortMaster"
elif [ -d "/opt/tools/PortMaster/" ]; then
    controlfolder="/opt/tools/PortMaster"
else
    controlfolder="$XDG_DATA_HOME/PortMaster"
fi

source "$controlfolder/control.txt"
[ -f "${controlfolder}/mod_${CFW_NAME}.txt" ] && source "${controlfolder}/mod_${CFW_NAME}.txt"

get_controls

GAMEDIR="/$directory/ports/rusty"
GAME="$GAMEDIR/rusty"
DATADIR="$GAMEDIR/gamedata"

cd "$GAMEDIR"
mkdir -p "$DATADIR" "$GAMEDIR/save"

if [ -f "$DATADIR/english.hdi" ]; then
    GAME_IMAGE="$DATADIR/english.hdi"
elif [ -f "$DATADIR/rusty.hdi" ]; then
    GAME_IMAGE="$DATADIR/rusty.hdi"
else
    echo "Rusty game image not found."
    echo "Place english.hdi or rusty.hdi in $DATADIR"
    pm_finish
    exit 1
fi

if [ ! -f "$DATADIR/FONT.ROM" ] || [ ! -f "$DATADIR/ym2608_adpcm_rom.bin" ]; then
    echo "Required PC-98 ROM files are missing from $DATADIR"
    echo "See gamedata/README.txt for the required files."
    pm_finish
    exit 1
fi

: > "$GAMEDIR/log.txt"
exec > >(tee "$GAMEDIR/log.txt") 2>&1

export SDL_GAMECONTROLLERCONFIG="$sdl_controllerconfig"
export LD_LIBRARY_PATH="$GAMEDIR/libs${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export RUSTY_ROM_DIR="$DATADIR"

"$GPTOKEYB" "$GAME" &
pm_platform_helper "$GAME" > /dev/null

"$GAME" "$GAME_IMAGE"

pm_finish
