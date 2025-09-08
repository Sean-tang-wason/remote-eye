# PowerShell script to compile Basler camera test
Write-Host "Setting up Visual Studio environment..." -ForegroundColor Green

# Try to find and set up Visual Studio environment
$vsSetupPaths = @(
    "C:\Program Files (x86)\Microsoft Visual Studio\2019\Professional\VC\Auxiliary\Build\vcvars64.bat",
    "C:\Program Files (x86)\Microsoft Visual Studio\2019\Community\VC\Auxiliary\Build\vcvars64.bat",
    "C:\Program Files\Microsoft Visual Studio\2022\Professional\VC\Auxiliary\Build\vcvars64.bat",
    "C:\Program Files\Microsoft Visual Studio\2022\Community\VC\Auxiliary\Build\vcvars64.bat"
)

$vsFound = $false
foreach ($path in $vsSetupPaths) {
    if (Test-Path $path) {
        Write-Host "Found Visual Studio setup: $path" -ForegroundColor Yellow
        $vsFound = $true
        break
    }
}

if (-not $vsFound) {
    Write-Host "ERROR: Could not find Visual Studio environment setup script" -ForegroundColor Red
    Write-Host "Trying to compile without environment setup..." -ForegroundColor Yellow
}

Write-Host "Compiling test_basler_camera.cpp..." -ForegroundColor Green

# Set correct Pylon paths (found from environment analysis)
$PYLON_ROOT = "E:\pylon\Development"
$PYLON_INCLUDE = "$PYLON_ROOT\include"
$PYLON_LIB_DIR = "$PYLON_ROOT\lib\x64"
$PYLON_RUNTIME = "E:\pylon\Runtime\x64"

Write-Host "Using Pylon paths:" -ForegroundColor Cyan
Write-Host "  Include: $PYLON_INCLUDE" -ForegroundColor Cyan
Write-Host "  Library: $PYLON_LIB_DIR" -ForegroundColor Cyan
Write-Host "  Runtime: $PYLON_RUNTIME" -ForegroundColor Cyan
Write-Host ""

# Add Pylon runtime to PATH for DLL loading
$env:PATH = "$PYLON_RUNTIME;$env:PATH"

# Check if cl.exe is available
$clPath = Get-Command cl.exe -ErrorAction SilentlyContinue
if (-not $clPath) {
    Write-Host "cl.exe not found. Trying to set up Visual Studio environment..." -ForegroundColor Yellow
    
    # Try to set up VS environment using cmd
    foreach ($path in $vsSetupPaths) {
        if (Test-Path $path) {
            Write-Host "Setting up VS environment from: $path" -ForegroundColor Yellow
            cmd /c "`"$path`" && set" | ForEach-Object {
                if ($_ -match "^([^=]+)=(.*)$") {
                    [System.Environment]::SetEnvironmentVariable($matches[1], $matches[2], "Process")
                }
            }
            break
        }
    }
}

# Check again if cl.exe is available
$clPath = Get-Command cl.exe -ErrorAction SilentlyContinue
if (-not $clPath) {
    Write-Host "ERROR: cl.exe still not found. Cannot compile." -ForegroundColor Red
    Write-Host "Please ensure Visual Studio is properly installed." -ForegroundColor Red
    exit 1
}

Write-Host "Found cl.exe at: $($clPath.Source)" -ForegroundColor Green

# Compile command
$compileArgs = @(
    "/EHsc",
    "/MD",
    "/I`"$PYLON_INCLUDE`"",
    "test_basler_camera.cpp",
    "/link",
    "/LIBPATH:`"$PYLON_LIB_DIR`"",
    "PylonBase_v10.lib",
    "PylonUtility_v10.lib",
    "GenApi_MD_VC141_v3_1_Basler_pylon_v3.lib",
    "GCBase_MD_VC141_v3_1_Basler_pylon_v3.lib",
    "/OUT:test_basler_camera.exe"
)

Write-Host "Executing: cl.exe $($compileArgs -join ' ')" -ForegroundColor Yellow

try {
    & cl.exe $compileArgs
    $exitCode = $LASTEXITCODE
    
    if ($exitCode -eq 0) {
        Write-Host ""
        Write-Host "✓ Compilation successful!" -ForegroundColor Green
        Write-Host "Running test..." -ForegroundColor Green
        Write-Host ""
        
        if (Test-Path "test_basler_camera.exe") {
            & .\test_basler_camera.exe
        } else {
            Write-Host "ERROR: test_basler_camera.exe was not created" -ForegroundColor Red
        }
    } else {
        Write-Host ""
        Write-Host "✗ Compilation failed with error code $exitCode" -ForegroundColor Red
    }
} catch {
    Write-Host "ERROR: Failed to execute cl.exe: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host ""
Write-Host "Press any key to continue..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")