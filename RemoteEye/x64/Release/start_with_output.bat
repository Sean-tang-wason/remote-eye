@echo off
echo Starting GoalkeeperAnalysis with console output capture...
echo ========================================
echo.
echo Stopping existing instance if running...
taskkill /f /im GoalkeeperAnalysis.exe 2>nul
echo.
echo Starting program with output redirection...
echo Check the console window for initialization messages.
echo Look for:
echo - "Camera initialized successfully"
echo - Any error messages about camera or Pylon
echo - Feature detection status
echo.
echo Press Ctrl+C to stop the program when done testing.
echo ========================================
echo.
GoalkeeperAnalysis.exe