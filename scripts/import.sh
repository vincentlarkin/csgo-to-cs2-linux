#!/bin/bash
# Run CS2's source1import.exe under Proton. Usage: import.sh <source1import args...>
. "$(dirname "$0")/cs2env.sh"
cd "$C/game/csgo/import_scripts"
"$PROTON/proton" run "$C/game/bin/win64/source1import.exe" "$@"
