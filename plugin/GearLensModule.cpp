// GearLensModule.cpp - the whole native side of GearLens: nui (plugin/nui, an unchanged copy of
// github.com/jintawk/nui 1.2.10) compiled into one 32-bit DLL, libs/_gearlens.dll.
//
// Everything else (the hook, the renderer, the shared texture cache, the Lua API) comes from nui.
// Build it with build.sh (or build.bat on Windows with MSYS2).
#include <windows.h>

#include "host.hpp"

namespace {
// "name" is the client name nui reports in status() (15 characters at most); "version" is what
// nui.version() returns. The DLL keeps its own version: it only changes when plugin/ changes.
nui::HostConfig const kConfig {"gearlens", "1.0"};
}  // namespace

BOOL WINAPI DllMain(HINSTANCE, DWORD reason, LPVOID) {
    // host_detach() touches no Direct3D, takes no lock and waits on nothing, so it is safe here.
    if (reason == DLL_PROCESS_DETACH) nui::host_detach();
    return TRUE;
}

extern "C" __declspec(dllexport) int __cdecl luaopen__gearlens(lua_State* L) {
    return nui::host_open(L, kConfig);
}
