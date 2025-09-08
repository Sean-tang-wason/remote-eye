@echo off
echo ========================================
echo RemoteEye Show Face Function Diagnosis
echo ========================================
echo.

echo 1. Checking program status...
tasklist | findstr GoalkeeperAnalysis
if %errorlevel% == 0 (
    echo [OK] Program is running
) else (
    echo [ERROR] Program not running
    echo Please start GoalkeeperAnalysis.exe first
    pause
    exit /b 1
)
echo.

echo 2. Checking camera-related DLL files...
if exist PylonC_v10.dll (
    echo [OK] PylonC_v10.dll exists
) else (
    echo [ERROR] PylonC_v10.dll missing
)

if exist "opencv_world310.dll" (
    echo [OK] opencv_world310.dll exists
) else (
    echo [ERROR] opencv_world310.dll missing
)
echo.

echo 3. Checking window processes...
echo Checking for display windows...
tasklist /fi "imagename eq GoalkeeperAnalysis.exe" /fo table
echo.

echo 4. Checking memory usage...
for /f "tokens=5" %%a in ('tasklist /fi "imagename eq GoalkeeperAnalysis.exe" /fo csv ^| findstr GoalkeeperAnalysis') do (
    echo Memory usage: %%a
)
echo.

echo ========================================
echo Diagnosis Complete
echo ========================================
echo.
echo If Show Face button shows no image, possible causes:
echo 1. Camera not connected or initialization failed
echo 2. Camera driver issues
echo 3. Image capture thread not started
echo 4. Feature detection algorithm returns empty results
echo 5. Display window creation failed (headless mode)
echo.
echo Suggested actions:
echo 1. Check camera connection
echo 2. Restart program
echo 3. Check program console output
echo 4. Verify camera permissions
echo.
pause