#!/bin/sh
# Builds libs/_gearlens.dll: GearLensModule.cpp plus the whole nui library, one static 32-bit DLL.
#
#   sh plugin/build.sh                      (MSYS2 MINGW32 window, Linux or WSL)
#   NUI_GXX=<g++> sh plugin/build.sh        pick the compiler
#
# Unload GearLens first (//lua unload gearlens): the game locks a loaded DLL.
set -e
cd "$(dirname "$0")"
if [ -n "$NUI_GXX" ]; then GXX="$NUI_GXX"
elif command -v i686-w64-mingw32-g++ >/dev/null 2>&1; then GXX=i686-w64-mingw32-g++
else GXX=g++; fi            # MSYS2 MINGW32: plain g++ is the 32-bit MinGW compiler
OUT="${NUI_OUT:-../libs/_gearlens.dll}"
mkdir -p "$(dirname "$OUT")"
"$GXX" -std=c++17 -O2 -m32 -shared -Wall -Wextra -Inui \
    GearLensModule.cpp nui/*.cpp exports.def \
    -o "$OUT" -s -static -static-libgcc -static-libstdc++
echo "built libs/_gearlens.dll"
