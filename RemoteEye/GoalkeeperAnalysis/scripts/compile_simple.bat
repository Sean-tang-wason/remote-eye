@echo off
echo ========================================
echo Compiling Simple Image Converter Tool
echo ========================================
echo.

REM Check if source file exists
if not exist "SimpleImageConverter.cpp" (
    echo Error: SimpleImageConverter.cpp not found
    pause
    exit /b 1
)

REM Set OpenCV paths
set OPENCV_DIR=D:\programme\RemoteEye\dependencies\opencv\build
set OPENCV_INCLUDE=%OPENCV_DIR%\include
set OPENCV_LIB=%OPENCV_DIR%\x64\vc14\lib
set OPENCV_BIN=%OPENCV_DIR%\bin

REM Check if OpenCV exists
if not exist "%OPENCV_INCLUDE%" (
    echo Error: OpenCV include directory not found: %OPENCV_INCLUDE%
    pause
    exit /b 1
)

if not exist "%OPENCV_LIB%" (
    echo Error: OpenCV library directory not found: %OPENCV_LIB%
    pause
    exit /b 1
)

echo Compiling...
echo.

REM Try to find and use Visual Studio compiler
where cl >nul 2>&1
if %errorlevel% equ 0 (
    echo Using Microsoft Visual C++ Compiler
    cl /EHsc /std:c++17 /I"%OPENCV_INCLUDE%" SimpleImageConverter.cpp /link /LIBPATH:"%OPENCV_LIB%" opencv_world310.lib /out:SimpleImageConverter.exe
    goto :check_result
)

REM Try to find and use GCC compiler
where g++ >nul 2>&1
if %errorlevel% equ 0 (
    echo Using GCC Compiler
    g++ -std=c++14 -I"%OPENCV_INCLUDE%" SimpleImageConverter.cpp -L"%OPENCV_LIB%" -lopencv_world310 -static-libgcc -static-libstdc++ -o SimpleImageConverter.exe
    goto :check_result
)

echo Error: No C++ compiler found
echo Please install one of the following:
echo - Microsoft Visual Studio (cl.exe)
echo - MinGW-w64 (g++.exe)
echo Or run this script from Visual Studio Developer Command Prompt
pause
exit /b 1

:check_result
if exist "SimpleImageConverter.exe" (
    echo.
    echo Compilation successful!
    echo Generated executable: SimpleImageConverter.exe
    echo.
    echo Copying necessary DLL files...
    if exist "%OPENCV_BIN%\opencv_world310.dll" (
        copy "%OPENCV_BIN%\opencv_world310.dll" . >nul
        echo Copied opencv_world310.dll
    )
    if exist "%OPENCV_BIN%\opencv_ffmpeg310_64.dll" (
        copy "%OPENCV_BIN%\opencv_ffmpeg310_64.dll" . >nul
        echo Copied opencv_ffmpeg310_64.dll
    )
    echo.
    echo Usage:
    echo 1. Double-click SimpleImageConverter.exe to run
    echo 2. Or run from command line: .\SimpleImageConverter.exe
    echo.
    echo Run the program now? (Y/N)
    set /p run_now=
    if /i "%run_now%"=="Y" (
        echo Starting program...
        SimpleImageConverter.exe
    )
) else (
    echo Compilation failed!
    echo Please check error messages and try again
)

echo.
echo Press any key to exit...
pause >nul