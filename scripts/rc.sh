#!/bin/bash
# Run CS2 resourcecompiler under Proton. Usage: rc.sh <args...>; give input files as "$(winpath file)".
. "$(dirname "$0")/cs2env.sh"
cd "$C/game/bin/win64"
"$PROTON/proton" run "$C/game/bin/win64/resourcecompiler.exe" "$@"
