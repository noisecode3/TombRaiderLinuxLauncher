#!/bin/bash
set -euo pipefail

ROOT="$(dirname "$(readlink -f "$0")")"
CONTY="$ROOT/conty/conty.sh"
STORE="$ROOT/conty/.nvim"

mkdir -p "$STORE"/{config,data,state,cache}

# -u: use the project file instead of any init.lua
# XDG_*: keep plugins, history and cache inside the project
exec "$CONTY" env \
    XDG_CONFIG_HOME="$STORE/config" \
    XDG_DATA_HOME="$STORE/data" \
    XDG_STATE_HOME="$STORE/state" \
    XDG_CACHE_HOME="$STORE/cache" \
    nvim -u "$ROOT/.neovim.lua" "${@:-src}"
