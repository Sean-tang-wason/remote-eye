@echo off
echo Compiling camera test program...

set PYLON_ROOT=d:\programme\RemoteEye\dependencies\pylon
set INCLUDE_PATH=%PYLON_ROOT%\include
set LIB_PATH=%PYLON_ROOT%\lib\x64

cl /EHsc /I"%INCLUDE_PATH%" test_camera.cpp /link /LIBPATH:"%LIB_PATH%" PylonBase_v10.lib PylonC_v10.lib /OUT:test_camera.exe

if %ERRORLEVEL% EQU 0 (
    echo Compilation successful!
    echo Running camera test...
    test_camera.exe
) else (
    echo Compilation failed!
)

pause