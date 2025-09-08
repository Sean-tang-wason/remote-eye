# PowerShell script to configure Visual Studio and Pylon environment variables
# Run as Administrator for system-wide changes

Write-Host "Configuring Visual Studio and Pylon environment variables..." -ForegroundColor Green

# Check if running as Administrator
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")

if (-not $isAdmin) {
    Write-Host "Warning: Not running as Administrator. Changes will be user-specific only." -ForegroundColor Yellow
    $scope = "User"
} else {
    Write-Host "Running as Administrator. Making system-wide changes." -ForegroundColor Green
    $scope = "Machine"
}

# Visual Studio paths
$vsInstallDir = "C:\Program Files (x86)\Microsoft Visual Studio\2017\BuildTools"
$vcToolsDir = "$vsInstallDir\VC\Tools\MSVC\14.16.27023"
$windowsSdkDir = "C:\Program Files (x86)\Windows Kits\10"
$windowsSDKVersion = "10.0.18362.0"

# Pylon paths
$pylonRoot = "E:\pylon\Development"
$pylonRuntime = "E:\pylon"

# Get current PATH
$currentPath = [Environment]::GetEnvironmentVariable("PATH", $scope)

# Add Visual Studio tools to PATH if not already present
$vsToolsPath = "$vcToolsDir\bin\Hostx64\x64"
$sdkBinPath = "$windowsSdkDir\bin\$windowsSDKVersion\x64"

if ($currentPath -notlike "*$vsToolsPath*") {
    Write-Host "Adding Visual Studio tools to PATH: $vsToolsPath"
    $newPath = "$vsToolsPath;$currentPath"
    [Environment]::SetEnvironmentVariable("PATH", $newPath, $scope)
}

if ($currentPath -notlike "*$sdkBinPath*") {
    Write-Host "Adding Windows SDK to PATH: $sdkBinPath"
    $currentPath = [Environment]::GetEnvironmentVariable("PATH", $scope)
    $newPath = "$sdkBinPath;$currentPath"
    [Environment]::SetEnvironmentVariable("PATH", $newPath, $scope)
}

if ($currentPath -notlike "*$pylonRuntime*") {
    Write-Host "Adding Pylon runtime to PATH: $pylonRuntime"
    $currentPath = [Environment]::GetEnvironmentVariable("PATH", $scope)
    $newPath = "$pylonRuntime;$currentPath"
    [Environment]::SetEnvironmentVariable("PATH", $newPath, $scope)
}

# Set INCLUDE environment variable
$includeVar = "$vcToolsDir\include;$windowsSdkDir\Include\$windowsSDKVersion\ucrt;$windowsSdkDir\Include\$windowsSDKVersion\shared;$windowsSdkDir\Include\$windowsSDKVersion\um;$pylonRoot\include"
[Environment]::SetEnvironmentVariable("INCLUDE", $includeVar, $scope)
Write-Host "Set INCLUDE variable"

# Set LIB environment variable
$libVar = "$vcToolsDir\lib\x64;$windowsSdkDir\Lib\$windowsSDKVersion\ucrt\x64;$windowsSdkDir\Lib\$windowsSDKVersion\um\x64;$pylonRoot\lib\x64"
[Environment]::SetEnvironmentVariable("LIB", $libVar, $scope)
Write-Host "Set LIB variable"

# Set Pylon specific variables
[Environment]::SetEnvironmentVariable("PYLON_ROOT", $pylonRoot, $scope)
[Environment]::SetEnvironmentVariable("PYLON_DEV_DIR", $pylonRoot, $scope)
Write-Host "Set Pylon environment variables"

Write-Host "\nEnvironment configuration complete!" -ForegroundColor Green
Write-Host "Please restart your command prompt or PowerShell to use the new environment." -ForegroundColor Yellow
Write-Host "\nTo verify the setup, run: cl.exe" -ForegroundColor Cyan

# Test if cl.exe is now available
Write-Host "\nTesting compiler availability..."
try {
    $clPath = Get-Command cl.exe -ErrorAction Stop
    Write-Host "✓ Compiler found at: $($clPath.Source)" -ForegroundColor Green
} catch {
    Write-Host "✗ Compiler not found in PATH. You may need to restart your terminal." -ForegroundColor Red
}