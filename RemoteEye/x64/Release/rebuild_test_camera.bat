@echo off
echo Rebuilding test_camera with debug output...

set VS_DEV_CMD="C:\Program Files (x86)\Microsoft Visual Studio\2017\Community\Common7\Tools\VsDevCmd.bat"
set PROJECT_DIR=d:\programme\RemoteEye\RemoteEye
set CURRENT_DIR=%CD%

echo Setting up Visual Studio environment...
call %VS_DEV_CMD%

echo Changing to project directory...
cd /d "%PROJECT_DIR%"

echo Building test_camera project...
msbuild test_camera.vcxproj /p:Configuration=Release /p:Platform=x64 /v:minimal

if %ERRORLEVEL% EQU 0 (
    echo Build successful!
    echo Returning to original directory...
    cd /d "%CURRENT_DIR%"
    echo Running updated test_camera.exe...
    echo.
    .\test_camera.exe
) else (
    echo Build failed!
    cd /d "%CURRENT_DIR%"
)

echo.
echo Done.
pause