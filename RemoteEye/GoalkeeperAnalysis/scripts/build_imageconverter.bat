@echo off
echo ========================================
echo Basler相机图像转换工具 - 编译脚本
echo ========================================
echo.

:: 设置编码为UTF-8
chcp 65001 > nul

:: 检查是否存在必要的文件
if not exist "ImageConverter.h" (
    echo 错误：找不到 ImageConverter.h 文件
    echo 请确保在正确的目录中运行此脚本
    pause
    exit /b 1
)

if not exist "ImageConverter.cpp" (
    echo 错误：找不到 ImageConverter.cpp 文件
    pause
    exit /b 1
)

:: 设置OpenCV路径（请根据实际安装路径修改）
set OPENCV_DIR=D:\programme\RemoteEye\dependencies\opencv\build
set OPENCV_INCLUDE=%OPENCV_DIR%\include
set OPENCV_LIB=%OPENCV_DIR%\x64\vc15\lib
set OPENCV_BIN=%OPENCV_DIR%\x64\vc15\bin

:: 设置Pylon SDK路径
set PYLON_DIR=D:\programme\RemoteEye\dependencies\pylon
set PYLON_INCLUDE=%PYLON_DIR%\include
set PYLON_LIB=%PYLON_DIR%\lib\x64

:: 检查OpenCV是否存在
if not exist "%OPENCV_INCLUDE%" (
    echo 警告：OpenCV包含目录不存在: %OPENCV_INCLUDE%
    echo 请检查OpenCV安装路径
)

if not exist "%OPENCV_LIB%" (
    echo 警告：OpenCV库目录不存在: %OPENCV_LIB%
    echo 请检查OpenCV安装路径
)

:: 检查Pylon SDK是否存在
if not exist "%PYLON_INCLUDE%" (
    echo 警告：Pylon SDK包含目录不存在: %PYLON_INCLUDE%
    echo Basler相机功能可能无法使用
)

:: 创建输出目录
if not exist "build" mkdir build
cd build

echo 开始编译...
echo.

:: 检查是否有Visual Studio编译器
where cl.exe > nul 2>&1
if %errorlevel% neq 0 (
    echo 正在设置Visual Studio环境...
    
    :: 尝试找到Visual Studio
    if exist "C:\Program Files (x86)\Microsoft Visual Studio\2019\Professional\VC\Auxiliary\Build\vcvars64.bat" (
        call "C:\Program Files (x86)\Microsoft Visual Studio\2019\Professional\VC\Auxiliary\Build\vcvars64.bat"
    ) else if exist "C:\Program Files (x86)\Microsoft Visual Studio\2019\Community\VC\Auxiliary\Build\vcvars64.bat" (
        call "C:\Program Files (x86)\Microsoft Visual Studio\2019\Community\VC\Auxiliary\Build\vcvars64.bat"
    ) else if exist "C:\Program Files (x86)\Microsoft Visual Studio\2017\Professional\VC\Auxiliary\Build\vcvars64.bat" (
        call "C:\Program Files (x86)\Microsoft Visual Studio\2017\Professional\VC\Auxiliary\Build\vcvars64.bat"
    ) else if exist "C:\Program Files (x86)\Microsoft Visual Studio\2017\Community\VC\Auxiliary\Build\vcvars64.bat" (
        call "C:\Program Files (x86)\Microsoft Visual Studio\2017\Community\VC\Auxiliary\Build\vcvars64.bat"
    ) else (
        echo 错误：找不到Visual Studio编译器
        echo 请安装Visual Studio 2017或更高版本
        pause
        exit /b 1
    )
)

:: 编译ImageConverter库
echo 编译ImageConverter库...
cl.exe /c /EHsc /std:c++17 /DNOMINMAX ^
    /I"%OPENCV_INCLUDE%" ^
    /I"%PYLON_INCLUDE%" ^
    /I".." ^
    "..\ImageConverter.cpp" ^
    "..\BaslerCamera.cpp"

if %errorlevel% neq 0 (
    echo 编译ImageConverter库失败
    pause
    exit /b 1
)

:: 编译主程序
echo 编译主程序...
cl.exe /EHsc /std:c++17 /DNOMINMAX ^
    /I"%OPENCV_INCLUDE%" ^
    /I"%PYLON_INCLUDE%" ^
    /I".." ^
    "..\ImageConverterExample.cpp" ^
    "ImageConverter.obj" ^
    "BaslerCamera.obj" ^
    /link ^
    /LIBPATH:"%OPENCV_LIB%" ^
    /LIBPATH:"%PYLON_LIB%" ^
    opencv_world310.lib ^
    PylonBase_v6_3.lib ^
    PylonUtility_v6_3.lib ^
    GenApi_MD_VC141_v3_1_Basler_pylon.lib ^
    /OUT:ImageConverter.exe

if %errorlevel% neq 0 (
    echo 编译主程序失败
    echo 尝试不链接Pylon库（仅OpenCV功能）...
    
    cl.exe /EHsc /std:c++17 /DNOMINMAX ^
        /I"%OPENCV_INCLUDE%" ^
        /I".." ^
        "..\ImageConverterExample.cpp" ^
        "ImageConverter.obj" ^
        /link ^
        /LIBPATH:"%OPENCV_LIB%" ^
        opencv_world310.lib ^
        /OUT:ImageConverter_OpenCVOnly.exe
    
    if %errorlevel% neq 0 (
        echo 编译失败
        pause
        exit /b 1
    ) else (
        echo 编译成功（仅OpenCV功能）！
        echo 可执行文件：ImageConverter_OpenCVOnly.exe
    )
) else (
    echo 编译成功！
    echo 可执行文件：ImageConverter.exe
)

:: 复制必要的DLL文件
echo.
echo 复制依赖库...
if exist "%OPENCV_BIN%\opencv_world310.dll" (
    copy "%OPENCV_BIN%\opencv_world310.dll" . > nul
    echo 已复制 opencv_world310.dll
)

if exist "%OPENCV_BIN%\opencv_ffmpeg310_64.dll" (
    copy "%OPENCV_BIN%\opencv_ffmpeg310_64.dll" . > nul
    echo 已复制 opencv_ffmpeg310_64.dll
)

:: 复制Pylon DLL（如果存在）
if exist "%PYLON_DIR%\bin\PylonBase_v6_3.dll" (
    copy "%PYLON_DIR%\bin\PylonBase_v6_3.dll" . > nul
    echo 已复制 PylonBase_v6_3.dll
)

if exist "%PYLON_DIR%\bin\PylonUtility_v6_3.dll" (
    copy "%PYLON_DIR%\bin\PylonUtility_v6_3.dll" . > nul
    echo 已复制 PylonUtility_v6_3.dll
)

if exist "%PYLON_DIR%\bin\GenApi_MD_VC141_v3_1_Basler_pylon.dll" (
    copy "%PYLON_DIR%\bin\GenApi_MD_VC141_v3_1_Basler_pylon.dll" . > nul
    echo 已复制 GenApi_MD_VC141_v3_1_Basler_pylon.dll
)

cd ..

echo.
echo ========================================
echo 编译完成！
echo ========================================
echo.
echo 使用方法：
echo 1. 单个文件转换：
echo    build\ImageConverter.exe convert input.jpg output.jpg
echo.
echo 2. 批量转换：
echo    build\ImageConverter.exe batch input_folder output_folder
echo.
echo 3. 相机捕获：
echo    build\ImageConverter.exe capture output.jpg
echo.
echo 4. 交互式使用：
echo    build\ImageConverter.exe
echo.
echo 注意：如果遇到DLL缺失错误，请检查依赖库路径设置
echo.
pause