@echo off
echo Setting up Visual Studio environment...

:: Try different Visual Studio versions
if exist "C:\Program Files (x86)\Microsoft Visual Studio\2019\Professional\VC\Auxiliary\Build\vcvars64.bat" (
    call "C:\Program Files (x86)\Microsoft Visual Studio\2019\Professional\VC\Auxiliary\Build\vcvars64.bat"
    goto :compile
)

if exist "C:\Program Files (x86)\Microsoft Visual Studio\2019\Community\VC\Auxiliary\Build\vcvars64.bat" (
    call "C:\Program Files (x86)\Microsoft Visual Studio\2019\Community\VC\Auxiliary\Build\vcvars64.bat"
    goto :compile
)

if exist "C:\Program Files\Microsoft Visual Studio\2022\Professional\VC\Auxiliary\Build\vcvars64.bat" (
    call "C:\Program Files\Microsoft Visual Studio\2022\Professional\VC\Auxiliary\Build\vcvars64.bat"
    goto :compile
)

if exist "C:\Program Files\Microsoft Visual Studio\2022\Community\VC\Auxiliary\Build\vcvars64.bat" (
    call "C:\Program Files\Microsoft Visual Studio\2022\Community\VC\Auxiliary\Build\vcvars64.bat"
    goto :compile
)

echo ERROR: Could not find Visual Studio environment setup script
echo Trying to compile without environment setup...

:compile
echo Compiling test_basler_camera.cpp...

:: Set correct Pylon paths (found from environment analysis)
set PYLON_ROOT=E:\pylon\Development
set PYLON_INCLUDE=%PYLON_ROOT%\include
set PYLON_LIB_DIR=%PYLON_ROOT%\lib\x64
set PYLON_RUNTIME=E:\pylon\Runtime\x64

echo Using Pylon paths:
echo   Include: %PYLON_INCLUDE%
echo   Library: %PYLON_LIB_DIR%
echo   Runtime: %PYLON_RUNTIME%
echo.

:: Add Pylon runtime to PATH for DLL loading
set PATH=%PYLON_RUNTIME%;%PATH%

:: Compile command with correct library names
cl.exe /EHsc /MD ^
    /I"%PYLON_INCLUDE%" ^
    test_basler_camera.cpp ^
    /link ^
    /LIBPATH:"%PYLON_LIB_DIR%" ^
    PylonBase_v10.lib ^
    PylonUtility_v10.lib ^
    GenApi_MD_VC141_v3_1_Basler_pylon_v3.lib ^
    GCBase_MD_VC141_v3_1_Basler_pylon_v3.lib ^
    /OUT:test_basler_camera.exe

if %ERRORLEVEL% EQU 0 (
    echo.
    echo ✓ Compilation successful!
    echo Running test...
    echo.
    test_basler_camera.exe
) else (
    echo.
    echo ✗ Compilation failed with error code %ERRORLEVEL%
    echo.
    echo Checking if cl.exe is available...
    where cl.exe
    if %ERRORLEVEL% NEQ 0 (
        echo cl.exe not found in PATH. Visual Studio environment not properly set up.
    )
)

echo.
echo Press any key to continue...
pause > nul