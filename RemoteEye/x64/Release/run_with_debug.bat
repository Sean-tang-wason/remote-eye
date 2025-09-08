@echo off
echo Starting GoalkeeperAnalysis with debug output...
set QT_LOGGING_RULES=*=true
set QT_DEBUG_CONSOLE=1
GoalkeeperAnalysis.exe > output_debug.txt 2> error_debug.txt
echo Exit code: %ERRORLEVEL%
echo Program finished.
pause