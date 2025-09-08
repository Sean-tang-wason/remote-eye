@echo off
echo Compiling camera test with minimal dependencies...

REM Set compiler path
set PATH=C:\Program Files (x86)\Microsoft Visual Studio\2017\BuildTools\VC\Tools\MSVC\14.16.27023\bin\Hostx64\x64;%PATH%

REM Try to compile with existing libraries
cl.exe /EHsc test_camera.cpp ^
    /I"d:\programme\RemoteEye\dependencies\pylon\include" ^
    /I"d:\programme\RemoteEye\dependencies\ucrt" ^
    /DWIN32_LEAN_AND_MEAN ^
    /link ^
    /LIBPATH:"d:\programme\RemoteEye\dependencies\pylon\lib\x64" ^
    PylonBase_v6_3.lib ^
    PylonUtility_v6_3.lib ^
    kernel32.lib ^
    user32.lib ^
    gdi32.lib ^
    winspool.lib ^
    comdlg32.lib ^
    advapi32.lib ^
    shell32.lib ^
    ole32.lib ^
    oleaut32.lib ^
    uuid.lib ^
    odbc32.lib ^
    odbccp32.lib

if %ERRORLEVEL% EQU 0 (
    echo Compilation successful!
    echo Running camera test...
    test_camera.exe
) else (
    echo Compilation failed with error code %ERRORLEVEL%
)

pause