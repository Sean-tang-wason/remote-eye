@echo off
echo Setting up Visual Studio Build Tools environment...

REM Set Visual Studio Build Tools paths
set VSINSTALLDIR=C:\Program Files (x86)\Microsoft Visual Studio\2017\BuildTools\
set VCINSTALLDIR=%VSINSTALLDIR%VC\
set VCVARSALL=%VCINSTALLDIR%Auxiliary\Build\vcvarsall.bat
set VCTOOLSDIR=%VCINSTALLDIR%Tools\MSVC\14.16.27023\
set WindowsSdkDir=C:\Program Files (x86)\Windows Kits\10\
set WindowsSDKVersion=10.0.18362.0

REM Set compiler and linker paths
set PATH=%VCTOOLSDIR%bin\Hostx64\x64;%WindowsSdkDir%bin\%WindowsSDKVersion%\x64;%PATH%
set INCLUDE=%VCTOOLSDIR%include;%WindowsSdkDir%Include\%WindowsSDKVersion%\ucrt;%WindowsSdkDir%Include\%WindowsSDKVersion%\shared;%WindowsSdkDir%Include\%WindowsSDKVersion%\um;%INCLUDE%
set LIB=%VCTOOLSDIR%lib\x64;%WindowsSdkDir%Lib\%WindowsSDKVersion%\ucrt\x64;%WindowsSdkDir%Lib\%WindowsSDKVersion%\um\x64;%LIB%

REM Set Pylon paths
set "PYLON_ROOT=E:\pylon\Development"
set "PYLON_RUNTIME=E:\pylon"
set "PATH=%PYLON_RUNTIME%;%PATH%"
set "INCLUDE=%PYLON_ROOT%\include;%INCLUDE%"
set "LIB=%PYLON_ROOT%\lib\x64;%LIB%"

echo Checking if cl.exe is available...
cl.exe 2>nul
if %errorlevel% neq 0 (
    echo ERROR: cl.exe not found in PATH
    echo PATH=%PATH%
    pause
    exit /b 1
)

echo Compiling test_basler_camera.cpp...
cl.exe /EHsc /I"%PYLON_ROOT%\include" test_basler_camera.cpp /link /LIBPATH:"%PYLON_ROOT%\lib\x64" PylonBase_v10.lib GCBase_MD_VC141_v3_1_Basler_pylon_v3.lib GenApi_MD_VC141_v3_1_Basler_pylon_v3.lib /out:test_basler_camera.exe

if %errorlevel% equ 0 (
    echo Compilation successful!
    echo Running test program...
    test_basler_camera.exe
) else (
    echo Compilation failed with error code %errorlevel%
)

pause