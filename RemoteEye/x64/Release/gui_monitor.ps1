# GUI Program Monitor for RemoteEye
# This script monitors a GUI application and watches for log files, error files, and process status

Write-Host "=== RemoteEye GUI Monitor ===" -ForegroundColor Green
Write-Host "This script monitors GUI program and watches for error files" -ForegroundColor Yellow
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
$monitorLog = "monitor_log_$timestamp.txt"

# Function to log messages
function Write-Log {
    param($Message, $Color = "White")
    $logEntry = "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') $Message"
    Write-Host $logEntry -ForegroundColor $Color
    Add-Content -Path $monitorLog -Value $logEntry
}

# Function to check for error files
function Check-ErrorFiles {
    $errorFiles = @("error.txt", "error_debug.txt", "stderr.txt", "debug_output.txt")
    
    foreach ($file in $errorFiles) {
        if (Test-Path $file) {
            $content = Get-Content $file -ErrorAction SilentlyContinue
            if ($content -and $content.Length -gt 0) {
                Write-Log "Found content in $($file):" "Yellow"
                foreach ($line in $content) {
                    if ($line.Trim()) {
                        Write-Log "  $line" "Red"
                    }
                }
            }
        }
    }
}

# Function to monitor process
function Monitor-Process {
    param($ProcessName)
    
    $processes = Get-Process -Name $ProcessName -ErrorAction SilentlyContinue
    if ($processes) {
        foreach ($proc in $processes) {
            Write-Log "Process found: $ProcessName (PID: $($proc.Id), CPU: $($proc.CPU), Memory: $([math]::Round($proc.WorkingSet64/1MB, 2)) MB)" "Green"
        }
        return $true
    }
    return $false
}

Write-Log "Starting GUI monitoring..." "Green"
Write-Log "Monitor log: $monitorLog" "Yellow"

try {
    # Clear existing error files
    $errorFiles = @("error.txt", "error_debug.txt", "stderr.txt", "debug_output.txt")
    foreach ($file in $errorFiles) {
        if (Test-Path $file) {
            Clear-Content $file
            Write-Log "Cleared existing $file" "Yellow"
        }
    }
    
    Write-Log "Starting GoalkeeperAnalysis.exe..." "Cyan"
    
    # Start the GUI program
    $process = Start-Process -FilePath "GoalkeeperAnalysis.exe" -PassThru -WindowStyle Normal
    
    if ($process) {
        Write-Log "Program started successfully (PID: $($process.Id))" "Green"
        Write-Log "Monitoring for 30 seconds or until program exits..." "Yellow"
        
        $startTime = Get-Date
        $maxWaitTime = 30 # seconds
        
        while (((Get-Date) - $startTime).TotalSeconds -lt $maxWaitTime) {
            # Check if process is still running
            if ($process.HasExited) {
                Write-Log "Program exited with code: $($process.ExitCode)" $(if ($process.ExitCode -eq 0) { "Green" } else { "Red" })
                break
            }
            
            # Check for error files
            Check-ErrorFiles
            
            # Check process status
            if ((Get-Date).Second % 10 -eq 0) {
                Monitor-Process "GoalkeeperAnalysis"
            }
            
            Start-Sleep -Seconds 1
        }
        
        # Final check for errors
        Write-Log "Final error file check..." "Yellow"
        Check-ErrorFiles
        
        # If process is still running, ask user what to do
        if (-not $process.HasExited) {
            Write-Log "Program is still running after $maxWaitTime seconds" "Yellow"
            $choice = Read-Host "Do you want to (K)ill the process, (W)ait longer, or (E)xit monitor? [K/W/E]"
            
            switch ($choice.ToUpper()) {
                "K" {
                    Write-Log "Terminating process..." "Yellow"
                    $process.Kill()
                    $process.WaitForExit(5000)
                    Write-Log "Process terminated" "Red"
                }
                "W" {
                    Write-Log "Continuing to monitor..." "Yellow"
                    Write-Log "Press Ctrl+C to stop monitoring" "Yellow"
                    while (-not $process.HasExited) {
                        Check-ErrorFiles
                        Start-Sleep -Seconds 2
                    }
                }
                default {
                    Write-Log "Exiting monitor, leaving process running" "Yellow"
                }
            }
        }
        
    } else {
        Write-Log "Failed to start program" "Red"
    }
    
} catch {
    Write-Log "Error during monitoring: $($_.Exception.Message)" "Red"
}

Write-Log "Monitoring completed" "Green"
Write-Log "Check the monitor log file: $monitorLog" "Cyan"

Write-Host ""
Write-Host "=== Summary ===" -ForegroundColor Cyan
Write-Host "Monitor log saved to: $monitorLog" -ForegroundColor White
Write-Host "Check error files: error.txt, error_debug.txt, stderr.txt, debug_output.txt" -ForegroundColor White
Write-Host ""
Read-Host "Press Enter to exit"