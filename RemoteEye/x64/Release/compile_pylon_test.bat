@echo off
echo Compiling test_pylon_camera.cpp...

set VS_DEV_CMD="C:\Program Files (x86)\Microsoft Visual Studio\2017\Community\Common7\Tools\VsDevCmd.bat"
set PYLON_ROOT=d:\programme\RemoteEye\dependencies\pylon
set SOURCE_FILE=test_pylon_camera.cpp
set OUTPUT_FILE=test_pylon_camera.exe

echo Setting up Visual Studio environment...
call %VS_DEV_CMD%

echo.
echo Compiling with detailed output...
cl.exe /EHsc /MD /I"%PYLON_ROOT%\include" %SOURCE_FILE% /link /LIBPATH:"%PYLON_ROOT%\lib\x64" PylonBase_v10.lib PylonUtility_v10.lib GenApi_MD_VC141_v3_1_Basler_pylon.lib GCBase_MD_VC141_v3_1_Basler_pylon.lib /OUT:%OUTPUT_FILE%

if %ERRORLEVEL% EQU 0 (
    echo.
    echo Compilation successful!
    echo Running %OUTPUT_FILE%...
    echo ========================================
    .\%OUTPUT_FILE%
    echo ========================================
) else (
    echo.
    echo Compilation failed with error code %ERRORLEVEL%
)

echo.
echo Done.
pause