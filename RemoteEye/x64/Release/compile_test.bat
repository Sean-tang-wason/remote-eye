@echo off
echo Compiling Pylon test program...

set PYLON_DIR=d:\programme\RemoteEye\dependencies\pylon
set OPENCV_DIR=d:\programme\RemoteEye\dependencies\opencv
set VCVARS="C:\Program Files (x86)\Microsoft Visual Studio\2017\Community\VC\Auxiliary\Build\vcvars64.bat"

if not exist %VCVARS% (
    echo Visual Studio 2017 Community not found, trying alternative paths...
    set VCVARS="C:\Program Files (x86)\Microsoft Visual Studio\2019\Community\VC\Auxiliary\Build\vcvars64.bat"
    if not exist %VCVARS% (
        echo Visual Studio not found. Please install Visual Studio.
        pause
        exit /b 1
    )
)

echo Setting up Visual Studio environment...
call %VCVARS%

echo Compiling...
cl /EHsc /MD ^
   /I"%PYLON_DIR%\include" ^
   /I"%OPENCV_DIR%\build\include" ^
   simple_pylon_test.cpp ^
   /link ^
   /LIBPATH:"%PYLON_DIR%\lib\x64" ^
   /LIBPATH:"%OPENCV_DIR%\build\x64\vc14\lib" ^
   PylonBase_v10.lib ^
   PylonUtility_v10.lib ^
   GCBase_MD_VC141_v3_1_Basler_pylon_v3.lib ^
   GenApi_MD_VC141_v3_1_Basler_pylon_v3.lib ^
   opencv_world3416.lib ^
   /OUT:simple_pylon_test.exe

if %ERRORLEVEL% EQU 0 (
    echo Compilation successful!
    echo Running test...
    simple_pylon_test.exe
) else (
    echo Compilation failed!
)

pause