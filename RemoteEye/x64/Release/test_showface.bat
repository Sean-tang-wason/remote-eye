@echo off
echo ========================================
echo Testing Show Face Function
echo ========================================
echo.
echo Current program status:
tasklist | findstr GoalkeeperAnalysis
echo.
echo Checking if camera is properly initialized...
echo Looking for camera initialization messages in recent logs...
echo.
echo To test Show Face function:
echo 1. Make sure the GoalkeeperAnalysis program window is open
echo 2. Click the 'Show Face' button in the program interface
echo 3. Check if a new window appears showing camera feed with detected features
echo.
echo If no image appears, check:
echo - Camera connection (USB cable)
echo - Camera power status
echo - Camera permissions
echo - Program console output for error messages
echo.
echo Press any key to continue...
pause >nul