#!/bin/bash
# Run CS2 dmxconvert under Proton. Usage: dmx.sh <args...>; give files as "$(winpath file)".
. "$(dirname "$0")/cs2env.sh"
cd "$C/game/bin/win64"
"$PROTON/proton" run "$C/game/bin/win64/dmxconvert.exe" "$@"
