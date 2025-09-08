# 配置Visual Studio Build Tools环境变量
$VSInstallDir = "C:\Program Files (x86)\Microsoft Visual Studio\2017\BuildTools"
$VCToolsDir = "$VSInstallDir\VC\Tools\MSVC\14.16.27023"
$WindowsSDKDir = "C:\Program Files (x86)\Windows Kits\10"
$WindowsSDKVersion = "10.0.17763.0"

# 设置PATH
$env:PATH = "$VCToolsDir\bin\Hostx64\x64;$env:PATH"
$env:PATH = "$WindowsSDKDir\bin\$WindowsSDKVersion\x64;$env:PATH"

# 设置INCLUDE路径
$env:INCLUDE = "$VCToolsDir\include;$WindowsSDKDir\Include\$WindowsSDKVersion\ucrt;$WindowsSDKDir\Include\$WindowsSDKVersion\shared;$WindowsSDKDir\Include\$WindowsSDKVersion\um;$WindowsSDKDir\Include\$WindowsSDKVersion\winrt"

# 设置LIB路径
$env:LIB = "$VCToolsDir\lib\x64;$WindowsSDKDir\Lib\$WindowsSDKVersion\ucrt\x64;$WindowsSDKDir\Lib\$WindowsSDKVersion\um\x64"

# 设置Pylon环境变量
$PylonDir = "C:\Program Files\Basler\pylon 6\Development"
if (Test-Path $PylonDir) {
    $env:PYLON_ROOT = $PylonDir
    $env:PATH = "$PylonDir\bin\x64;$env:PATH"
    $env:INCLUDE = "$env:INCLUDE;$PylonDir\include"
    $env:LIB = "$env:LIB;$PylonDir\lib\x64"
    Write-Host "Pylon environment configured" -ForegroundColor Green
} else {
    Write-Host "Pylon not found at $PylonDir" -ForegroundColor Yellow
}

Write-Host "Visual Studio Build Tools environment configured" -ForegroundColor Green
Write-Host "Testing compiler..." -ForegroundColor Cyan

# 测试编译器
Write-Host "Testing cl.exe..." -ForegroundColor Cyan
$clTest = Get-Command cl.exe -ErrorAction SilentlyContinue
if ($clTest) {
    Write-Host "Compiler is available at: $($clTest.Source)" -ForegroundColor Green
} else {
    Write-Host "Compiler not found in PATH" -ForegroundColor Red
}

Write-Host "Environment setup complete. You can now compile C++ projects." -ForegroundColor Green