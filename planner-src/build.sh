#!/bin/bash
# Compiles the robot's planner to WebAssembly. Needs Emscripten (~/emsdk) and a checkout of aimbots-dev.
set -e
cd "$(dirname "$0")"
SRC="${AIMBOTS:-$HOME/aimbots-dev}/aimbots-src/src/informants/pathfinding"
source "${EMSDK_DIR:-$HOME/emsdk}/emsdk_env.sh" >/dev/null 2>&1
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
cp "$SRC"/* "$TMP"/
# The one change made to the robot's code: a small tolerance in has_LOS. Without it, rounding can put
# s at 0.9999999999999999 when a sight line ends on a corner, and the corner is wrongly called hidden.
OLD='if (s > 0 && s < 1 && t >= 0 && t <= 1) return false;'
NEW='if (s > 1e-9 \&\& s < 1 - 1e-9 \&\& t >= 0 \&\& t <= 1) return false;'
[ "$(grep -cF "$OLD" "$TMP/Viz_Graph.cpp")" = 1 ] || { echo "has_LOS has changed; check the patch"; exit 1; }
sed -i "s/${OLD//&/\\&}/$NEW/" "$TMP/Viz_Graph.cpp"
grep -n 'return false;' "$TMP/Viz_Graph.cpp"
em++ planner.cpp "$TMP/Viz_Graph.cpp" -I"$TMP" -std=c++20 -Oz -fno-exceptions -fno-rtti \
  -sMODULARIZE -sEXPORT_NAME=loadPlanner -sSINGLE_FILE -sSINGLE_FILE_BINARY_ENCODE=0 -sENVIRONMENT=web,node -sALLOW_MEMORY_GROWTH \
  -sEXPORTED_FUNCTIONS=_reset,_add_polygon,_add_corner,_build,_search,_edges,_sees,_result -sEXPORTED_RUNTIME_METHODS=HEAPF64 \
  -o ../planner.js
