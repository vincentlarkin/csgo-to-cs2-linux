#!/bin/bash
# Run resourcecompiler.exe with Proton's wine directly so its console output stays in this terminal.
# Usage: rc_direct.sh <args...>; give input files as "$(winpath file)".
. "$(dirname "$0")/cs2env.sh"
wine_direct "$C/game/bin/win64/resourcecompiler.exe" "$@"
