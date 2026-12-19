@echo off
rem Builds libs\_gearlens.dll with MSYS2's 32-bit MinGW (pacman -S mingw-w64-i686-gcc).
rem Unload GearLens first (//lua unload gearlens): the game locks a loaded DLL.
setlocal
if "%MSYS2%"=="" set MSYS2=C:\msys64
if not exist "%MSYS2%\usr\bin\bash.exe" (
    echo MSYS2 not found at %MSYS2%. Install it from https://www.msys2.org/ or set MSYS2=^<folder^>.
    pause
    exit /b 1
)
set MSYSTEM=MINGW32
set CHERE_INVOKING=1
cd /d "%~dp0"
"%MSYS2%\usr\bin\bash.exe" -lc "sh ./build.sh"
pause
