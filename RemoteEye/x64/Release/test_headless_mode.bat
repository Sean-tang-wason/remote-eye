@echo off
echo Testing RemoteEye GoalkeeperAnalysis in headless mode...
echo.
echo Starting program...
start GoalkeeperAnalysis.exe
echo.
echo Waiting 5 seconds for initialization...
timeout /t 5 /nobreak >nul
echo.
echo Checking if program is running...
tasklist | findstr GoalkeeperAnalysis
if %errorlevel% == 0 (
    echo SUCCESS: Program is running in headless mode!
    echo.
    echo Stopping program...
    taskkill /f /im GoalkeeperAnalysis.exe >nul 2>&1
    echo Program stopped.
) else (
    echo FAILED: Program is not running.
)
echo.
echo Test completed.
pause