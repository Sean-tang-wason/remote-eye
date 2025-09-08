# Camera diagnosis script
Write-Host "=== Camera Diagnosis Script ===" -ForegroundColor Green

# Check if test_camera.exe exists
if (Test-Path "test_camera.exe") {
    Write-Host "\n1. Checking test_camera.exe dependencies..." -ForegroundColor Yellow
    
    # Try to get dependencies using PowerShell
    try {
        $dependencies = Get-Command "test_camera.exe" -ErrorAction SilentlyContinue
        if ($dependencies) {
            Write-Host "test_camera.exe found at: $($dependencies.Source)"
        }
    } catch {
        Write-Host "Could not analyze dependencies: $($_.Exception.Message)"
    }
} else {
    Write-Host "test_camera.exe not found!" -ForegroundColor Red
}

# Check Pylon DLLs
Write-Host "\n2. Checking Pylon DLLs in current directory..." -ForegroundColor Yellow
$pylonDlls = Get-ChildItem -Name "*pylon*.dll", "*Pylon*.dll", "*GC*.dll", "*GenApi*.dll" | Sort-Object
if ($pylonDlls.Count -gt 0) {
    Write-Host "Found Pylon DLLs:"
    foreach ($dll in $pylonDlls) {
        $fileInfo = Get-Item $dll
        Write-Host "  $dll (Size: $($fileInfo.Length) bytes, Modified: $($fileInfo.LastWriteTime))"
    }
} else {
    Write-Host "No Pylon DLLs found in current directory" -ForegroundColor Red
}

# Check USB devices
Write-Host "\n3. Checking USB devices..." -ForegroundColor Yellow
try {
    $usbDevices = Get-WmiObject -Class Win32_USBControllerDevice | ForEach-Object { [wmi]($_.Dependent) } | Where-Object { $_.Description -like '*Basler*' -or $_.Name -like '*Basler*' -or $_.Description -like '*Camera*' }
    if ($usbDevices) {
        Write-Host "Found USB camera devices:"
        foreach ($device in $usbDevices) {
            Write-Host "  Name: $($device.Name)"
            Write-Host "  Description: $($device.Description)"
            Write-Host "  Status: $($device.Status)"
            Write-Host "  Device ID: $($device.DeviceID)"
            Write-Host "  ---"
        }
    } else {
        Write-Host "No USB camera devices found" -ForegroundColor Red
    }
} catch {
    Write-Host "Error checking USB devices: $($_.Exception.Message)" -ForegroundColor Red
}

# Check Windows services
Write-Host "\n4. Checking camera-related services..." -ForegroundColor Yellow
$services = Get-Service | Where-Object { $_.Name -like '*pylon*' -or $_.DisplayName -like '*pylon*' -or $_.DisplayName -like '*basler*' -or $_.DisplayName -like '*camera*' }
if ($services) {
    Write-Host "Found camera-related services:"
    foreach ($service in $services) {
        Write-Host "  $($service.Name): $($service.Status) - $($service.DisplayName)"
    }
} else {
    Write-Host "No camera-related services found"
}

# Check processes
Write-Host "\n5. Checking running processes..." -ForegroundColor Yellow
$processes = Get-Process | Where-Object { $_.ProcessName -like '*pylon*' -or $_.ProcessName -like '*basler*' -or $_.ProcessName -like '*camera*' }
if ($processes) {
    Write-Host "Found camera-related processes:"
    foreach ($process in $processes) {
        Write-Host "  $($process.ProcessName) (PID: $($process.Id))"
    }
} else {
    Write-Host "No camera-related processes running"
}

# Test Python Pylon again
Write-Host "\n6. Testing Python Pylon detection..." -ForegroundColor Yellow
try {
    $pythonResult = python -c "from pypylon import pylon; tlFactory = pylon.TlFactory.GetInstance(); devices = tlFactory.EnumerateDevices(); print(f'Python Pylon found {len(devices)} device(s)')"
    Write-Host "Python result: $pythonResult"
} catch {
    Write-Host "Python test failed: $($_.Exception.Message)" -ForegroundColor Red
}

# Run test_camera.exe with detailed output
Write-Host "\n7. Running test_camera.exe..." -ForegroundColor Yellow
try {
    $result = & ".\test_camera.exe" 2>&1
    Write-Host "test_camera.exe output:"
    Write-Host $result
} catch {
    Write-Host "Failed to run test_camera.exe: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "\n=== Diagnosis Complete ===" -ForegroundColor Green
Write-Host "Press any key to continue..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")