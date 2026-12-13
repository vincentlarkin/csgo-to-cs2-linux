# Sourced by the other scripts: where CS2 and Proton live, the Proton environment, and winpath.
# Override STEAM (default ~/.local/share/Steam) or PROTON (default "Proton - Experimental") if yours differ.
STEAM=${STEAM:-$HOME/.local/share/Steam}
C="$STEAM/steamapps/common/Counter-Strike Global Offensive"
PROTON=${PROTON:-$STEAM/steamapps/common/Proton - Experimental}
export STEAM_COMPAT_DATA_PATH=$STEAM/steamapps/compatdata/730
export STEAM_COMPAT_CLIENT_INSTALL_PATH=$STEAM
# Steam sets these two when it starts a game, and Proton then maps the Steam library to drive S:.
# A bare `proton run` without them deletes S: again, so the drive would flip with whichever started last.
# Setting them here makes every launch match a normal Steam launch: the tools always run from S:.
export STEAM_COMPAT_INSTALL_PATH=$C
export STEAM_COMPAT_LIBRARY_PATHS=$STEAM/steamapps

# Create S: the way Proton does (the library's parent folder), for runs that skip Proton's setup
# (rc_direct.sh, mdl_direct.sh) and so that winpath sees the drive before the first Proton launch has made it.
cs2_gamedrive() {
    local lib dest link=$STEAM_COMPAT_DATA_PATH/pfx/dosdevices/s:
    [ -d "${link%/*}" ] || return 0
    lib=$(realpath -m -- "$STEAM/steamapps"); dest=$lib
    [ -w "${lib%/*}" ] && [ "$(stat -c %d -- "$lib")" = "$(stat -c %d -- "${lib%/*}")" ] && dest=${lib%/*}
    [ "$(readlink -- "$link")" = "$dest" ] || ln -sfn -- "$dest" "$link"
}

# winpath <unix path>: the Windows path the tools see for a file, e.g. S:\steamapps\common\... for game and
# content files and Z:\home\you\stage\... for files outside the Steam library. resourcecompiler rejects game
# or content files given on another drive than its own ("Failed to split full path"), so the drive with the
# longest matching root wins, as it does for Wine itself. A bonus: compiled materials record the path of their
# shader pack, and through S: that path no longer contains your home folder.
winpath() {
    local p root link best=Z: bestroot=/
    cs2_gamedrive
    p=$(realpath -m -- "$1")
    for link in "$STEAM_COMPAT_DATA_PATH"/pfx/dosdevices/[a-y]:; do
        [ -L "$link" ] || continue
        root=$(readlink -f -- "$link") && [ -d "$root" ] || continue
        case "$p/" in
            "${root%/}/"*) [ ${#root} -gt ${#bestroot} ] && best=${link##*/} bestroot=$root ;;
        esac
    done
    p=${p#"${bestroot%/}"}
    printf '%s%s' "${best^^}" "${p:-/}" | tr / '\\'
}

# Run a Windows tool with Proton's wine directly (no Proton setup step), so its console output stays in this terminal.
wine_direct() {
    local P=$PROTON/files
    cs2_gamedrive
    export WINEPREFIX=$STEAM_COMPAT_DATA_PATH/pfx WINEDEBUG=-all
    # Proton normally sets these; without them wine uses its builtin wined3d (OpenGL), which crashes resourcecompiler on GPU work
    export WINEDLLOVERRIDES="d3d11,d3d10core,dxgi,d3d12,d3d12core,d3d9=n"
    export PATH="$P/bin:$PATH" WINEDLLPATH="$P/lib/wine:$P/lib64/wine"
    cd "$C/game/bin/win64" && exec "$P/bin/wine" "$@"
}
