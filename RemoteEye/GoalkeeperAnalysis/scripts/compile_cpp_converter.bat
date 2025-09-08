@echo off
setlocal enabledelayedexpansion

echo Compiling C++ Image Converter using existing project configuration...
echo.

:: Use MSBuild to compile with existing project settings
echo Attempting to compile using MSBuild...

:: Create a temporary vcxproj file for our converter
echo Creating temporary project file...

(echo ^<?xml version="1.0" encoding="utf-8"?^>
echo ^<Project DefaultTargets="Build" ToolsVersion="15.0" xmlns="http://schemas.microsoft.com/developer/msbuild/2003"^>
echo   ^<ItemGroup Label="ProjectConfigurations"^>
echo     ^<ProjectConfiguration Include="Release^|x64"^>
echo       ^<Configuration^>Release^</Configuration^>
echo       ^<Platform^>x64^</Platform^>
echo     ^</ProjectConfiguration^>
echo   ^</ItemGroup^>
echo   ^<PropertyGroup Label="Globals"^>
echo     ^<ProjectGuid^>{12345678-1234-1234-1234-123456789012}^</ProjectGuid^>
echo     ^<WindowsTargetPlatformVersion^>10.0^</WindowsTargetPlatformVersion^>
echo   ^</PropertyGroup^>
echo   ^<Import Project="$(VCTargetsPath)\Microsoft.Cpp.Default.props" /^>
echo   ^<PropertyGroup Condition="'$(Configuration)^|$(Platform)'=='Release^|x64'" Label="Configuration"^>
echo     ^<ConfigurationType^>Application^</ConfigurationType^>
echo     ^<UseDebugLibraries^>false^</UseDebugLibraries^>
echo     ^<PlatformToolset^>v141^</PlatformToolset^>
echo     ^<CharacterSet^>MultiByte^</CharacterSet^>
echo   ^</PropertyGroup^>
echo   ^<Import Project="$(VCTargetsPath)\Microsoft.Cpp.props" /^>
echo   ^<Import Project="RemoteEyeIncludes.props" /^>
echo   ^<Import Project="RemoteEyeReleaseLibraries.props" /^>
echo   ^<ItemGroup^>
echo     ^<ClCompile Include="convert_image_cpp.cpp" /^>
echo     ^<ClCompile Include="stdafx.cpp"^>
echo       ^<PrecompiledHeader Condition="'$(Configuration)^|$(Platform)'=='Release^|x64'"^>Create^</PrecompiledHeader^>
echo     ^</ClCompile^>
echo   ^</ItemGroup^>
echo   ^<Import Project="$(VCTargetsPath)\Microsoft.Cpp.targets" /^>
echo ^</Project^>) > convert_image_cpp.vcxproj

echo Temporary project file created.
echo.

:: Try to build using MSBuild
echo Building with MSBuild...
msbuild convert_image_cpp.vcxproj /p:Configuration=Release /p:Platform=x64 /p:OutDir=.\Release\ /p:TargetName=convert_image_cpp

if %errorlevel% neq 0 (
    echo MSBuild compilation failed, trying alternative method...
    goto :alternative_compile
)

echo.
echo Copying executable...
if exist "Release\convert_image_cpp.exe" (
    copy "Release\convert_image_cpp.exe" . >nul
    echo Copied convert_image_cpp.exe to current directory
)

goto :test_executable

:alternative_compile
echo.
echo Trying direct compilation with cl.exe...

:: Try to find and use Visual Studio environment
for %%v in (2022 2019 2017 2015) do (
    for %%e in (Enterprise Professional Community BuildTools) do (
        set "VCVARS=C:\Program Files\Microsoft Visual Studio\%%v\%%e\VC\Auxiliary\Build\vcvars64.bat"
        if exist "!VCVARS!" (
            echo Found Visual Studio %%v %%e
            call "!VCVARS!" >nul 2>&1
            goto :compile_direct
        )
        set "VCVARS=C:\Program Files (x86)\Microsoft Visual Studio\%%v\%%e\VC\Auxiliary\Build\vcvars64.bat"
        if exist "!VCVARS!" (
            echo Found Visual Studio %%v %%e
            call "!VCVARS!" >nul 2>&1
            goto :compile_direct
        )
    )
)

echo Visual Studio not found, compilation failed.
goto :cleanup

:compile_direct
echo Compiling directly with cl.exe...
set OPENCV_DIR=D:\programme\RemoteEye\dependencies\opencv\build
cl /EHsc /I"%OPENCV_DIR%\include" /DNOMINMAX stdafx.cpp convert_image_cpp.cpp /link /LIBPATH:"%OPENCV_DIR%\x64\vc14\lib" opencv_world310.lib /OUT:convert_image_cpp.exe

if %errorlevel% neq 0 (
    echo Direct compilation also failed.
    goto :cleanup
)

:test_executable
echo.
if exist "convert_image_cpp.exe" (
    echo Compilation successful! Executable created: convert_image_cpp.exe
    echo.
    echo Copying required DLL files...
    set OPENCV_BIN=D:\programme\RemoteEye\dependencies\opencv\build\x64\vc14\bin
    if exist "%OPENCV_BIN%\opencv_world310.dll" (
        copy "%OPENCV_BIN%\opencv_world310.dll" . >nul 2>&1
        echo Copied opencv_world310.dll
    )
    if exist "%OPENCV_BIN%\opencv_ffmpeg310_64.dll" (
        copy "%OPENCV_BIN%\opencv_ffmpeg310_64.dll" . >nul 2>&1
        echo Copied opencv_ffmpeg310_64.dll
    )
    
    echo.
    echo Usage: convert_image_cpp.exe "path\to\image.bmp"
    echo.
    set /p "run_now=Do you want to test the converter now? (y/n): "
    if /i "!run_now!"=="y" (
        echo.
        echo Testing with sample image...
        convert_image_cpp.exe "D:\programme\RemoteEye\RemoteEye\GoalkeeperAnalysis\picture_convert\nonconverted\Image__2025-08-31__19-01-00.bmp"
    )
) else (
    echo Compilation failed - executable not found
)

:cleanup
echo.
echo Cleaning up temporary files...
if exist "convert_image_cpp.vcxproj" del convert_image_cpp.vcxproj >nul 2>&1
if exist "Release" rmdir /s /q Release >nul 2>&1
if exist "*.obj" del *.obj >nul 2>&1
if exist "*.pch" del *.pch >nul 2>&1

echo.
pause