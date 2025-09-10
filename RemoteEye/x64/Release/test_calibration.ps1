# Test Calibration Without Camera - RemoteEye Error Detection
# This script attempts to trigger calibration errors when no camera is connected

Write-Host "=== RemoteEye Calibration Test (No Camera) ===" -ForegroundColor Green
Write-Host "This script will test error detection when calibration is attempted without camera" -ForegroundColor Yellow
Write-Host "Working Directory: $(Get-Location)" -ForegroundColor Yellow
Write-Host ""

# Check if program exists
if (-not (Test-Path "GoalkeeperAnalysis.exe")) {
    Write-Host "ERROR: GoalkeeperAnalysis.exe not found" -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

# Create monitoring log
$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$testLog = "calibration_test_$timestamp.txt"

# Function to log messages
function Write-TestLog {
    param($Message, $Color = "White")
    $logEntry = "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') $Message"
    Write-Host $logEntry -ForegroundColor $Color
    Add-Content -Path $testLog -Value $logEntry
}

# Function to monitor all possible error/log files
function Monitor-AllFiles {
    $filesToCheck = @(
        "error.txt", "error_debug.txt", "stderr.txt", "debug_output.txt", "output.txt", "output_debug.txt",
        "runtime.log", "application.log", "calibration.log", "camera.log", "pylon.log",
        "*.log", "*.err", "*.out"
    )
    
    $foundErrors = $false
    
    foreach ($pattern in $filesToCheck) {
        $files = Get-ChildItem -Path $pattern -ErrorAction SilentlyContinue
        foreach ($file in $files) {
            if ($file.Length -gt 0) {
                $content = Get-Content $file.FullName -ErrorAction SilentlyContinue
                if ($content -and $content.Length -gt 0) {
                    Write-TestLog "Found content in $($file.Name):" "Yellow"
                    $foundErrors = $true
                    foreach ($line in $content) {
                        if ($line.Trim()) {
                            if ($line -match "error|Error|ERROR|exception|Exception|fail|Fail|FAIL") {
                                Write-TestLog "  [ERROR] $line" "Red"
                            } elseif ($line -match "warning|Warning|WARN|warn") {
                                Write-TestLog "  [WARN] $line" "Yellow"
                            } else {
                                Write-TestLog "  [INFO] $line" "White"
                            }
                        }
                    }
                    Write-TestLog "" "White"
                }
            }
        }
    }
    
    return $foundErrors
}

# Function to check Windows Event Log for application errors
function Check-EventLog {
    try {
        Write-TestLog "Checking Windows Event Log for recent application errors..." "Cyan"
        $events = Get-WinEvent -FilterHashtable @{LogName='Application'; Level=2; StartTime=(Get-Date).AddMinutes(-5)} -MaxEvents 10 -ErrorAction SilentlyContinue
        
        if ($events) {
            foreach ($event in $events) {
                if ($event.ProcessId -or $event.LevelDisplayName -eq "Error") {
                    Write-TestLog "Event Log Error: $($event.TimeCreated) - $($event.LevelDisplayName) - $($event.Message.Substring(0, [Math]::Min(100, $event.Message.Length)))..." "Red"
                }
            }
        } else {
            Write-TestLog "No recent application errors found in Event Log" "Green"
        }
    } catch {
        Write-TestLog "Could not access Event Log: $($_.Exception.Message)" "Yellow"
    }
}

Write-TestLog "Starting calibration test without camera..." "Green"
Write-TestLog "Test log: $testLog" "Yellow"

try {
    # Clear existing files
    $clearFiles = @("error.txt", "error_debug.txt", "stderr.txt", "debug_output.txt", "output.txt", "output_debug.txt")
    foreach ($file in $clearFiles) {
        if (Test-Path $file) {
            Clear-Content $file
            Write-TestLog "Cleared $file" "Yellow"
        }
    }
    
    Write-TestLog "Starting GoalkeeperAnalysis.exe for calibration test..." "Cyan"
    
    # Start the program
    $process = Start-Process -FilePath "GoalkeeperAnalysis.exe" -PassThru -WindowStyle Normal
    
    if ($process) {
        Write-TestLog "Program started (PID: $($process.Id))" "Green"
        Write-TestLog "Waiting 5 seconds for program to initialize..." "Yellow"
        Start-Sleep -Seconds 5
        
        # Check initial state
        Write-TestLog "Checking for initialization errors..." "Cyan"
        $hasErrors = Monitor-AllFiles
        
        if ($hasErrors) {
            Write-TestLog "Errors detected during initialization!" "Red"
        } else {
            Write-TestLog "No initialization errors detected" "Green"
        }
        
        Write-TestLog "Program is running. Please manually trigger calibration in the GUI..." "Yellow"
        Write-TestLog "This script will monitor for errors for the next 60 seconds" "Yellow"
        Write-TestLog "Or until you press Ctrl+C" "Yellow"
        
        $startTime = Get-Date
        $maxWaitTime = 60
        $lastCheck = Get-Date
        
        while (((Get-Date) - $startTime).TotalSeconds -lt $maxWaitTime -and -not $process.HasExited) {
            # Check every 2 seconds
            if (((Get-Date) - $lastCheck).TotalSeconds -ge 2) {
                $hasNewErrors = Monitor-AllFiles
                if ($hasNewErrors) {
                    Write-TestLog "New errors detected!" "Red"
                }
                $lastCheck = Get-Date
            }
            
            Start-Sleep -Milliseconds 500
        }
        
        if ($process.HasExited) {
            Write-TestLog "Program exited with code: $($process.ExitCode)" $(if ($process.ExitCode -eq 0) { "Green" } else { "Red" })
        } else {
            Write-TestLog "Test completed after $maxWaitTime seconds" "Yellow"
        }
        
        # Final comprehensive check
        Write-TestLog "Final comprehensive error check..." "Cyan"
        $finalErrors = Monitor-AllFiles
        
        # Check Event Log
        Check-EventLog
        
        if (-not $process.HasExited) {
            Write-TestLog "Program is still running. Terminating for cleanup..." "Yellow"
            $process.Kill()
            $process.WaitForExit(5000)
        }
        
    } else {
        Write-TestLog "Failed to start program" "Red"
    }
    
} catch {
    Write-TestLog "Error during test: $($_.Exception.Message)" "Red"
}

Write-TestLog "Calibration test completed" "Green"

Write-Host ""
Write-Host "=== Test Summary ===" -ForegroundColor Cyan
Write-Host "Test log saved to: $testLog" -ForegroundColor White
Write-Host "Manual steps performed:" -ForegroundColor Yellow
Write-Host "1. Started GoalkeeperAnalysis.exe" -ForegroundColor White
Write-Host "2. Monitored for initialization errors" -ForegroundColor White
Write-Host "3. Waited for manual calibration trigger" -ForegroundColor White
Write-Host "4. Monitored all log files and error outputs" -ForegroundColor White
Write-Host "5. Checked Windows Event Log" -ForegroundColor White
Write-Host ""
Write-Host "If no errors were detected, the program may:" -ForegroundColor Yellow
Write-Host "- Show errors only in GUI dialogs" -ForegroundColor White
Write-Host "- Write to different log locations" -ForegroundColor White
Write-Host "- Handle missing camera gracefully without logging" -ForegroundColor White
Write-Host ""
Read-Host "Press Enter to exit"