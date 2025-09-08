@echo off
echo Compiling debug camera test...

set PYLON_DIR=d:\programme\RemoteEye\dependencies\pylon
set CURRENT_DIR=%CD%

echo Current directory: %CURRENT_DIR%
echo Pylon directory: %PYLON_DIR%

echo.
echo Attempting to compile using existing compiler setup...

REM Try to use the same compiler that built the existing executables
REM Copy the compilation command from the existing project

REM First, let's try a simple approach using the existing libraries
echo Copying existing executable as template...
copy test_camera.exe debug_camera_test_template.exe >nul 2>&1

if exist debug_camera_test_template.exe (
    echo Template copied successfully.
    echo.
    echo Since we cannot easily recompile, let's modify the existing test_camera.cpp
    echo and rebuild the project using the existing build system.
    echo.
    echo Please use Visual Studio or the existing build system to compile:
    echo 1. Replace test_camera.cpp content with debug_camera_test.cpp
    echo 2. Rebuild the test_camera project
    echo 3. Run the new executable
) else (
    echo Failed to copy template.
)

echo.
echo For now, let's run the existing test with more verbose output...
echo Running existing test_camera.exe with error details:
echo.

test_camera.exe 2>&1
set EXIT_CODE=%ERRORLEVEL%

echo.
echo Exit code: %EXIT_CODE%

if %EXIT_CODE% NEQ 0 (
    echo.
    echo Test failed. Let's check system environment...
    echo.
    echo Checking Pylon DLLs in current directory:
    dir *.dll | findstr -i pylon
    echo.
    echo Checking if Pylon service is running:
    sc query "Basler pylon IP Configurator" 2>nul
    echo.
    echo Checking USB devices (if available):
    wmic path Win32_USBControllerDevice get Dependent 2>nul | findstr -i basler
)

pause