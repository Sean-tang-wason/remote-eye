# Debug Interaction Monitor for RemoteEye
# Captures actual program debug output and user interactions

Write-Host "=== RemoteEye Debug Interaction Monitor ===" -ForegroundColor Green
Write-Host "Monitoring program debug output and user interactions" -ForegroundColor Yellow
Write-Host "Working Directory: $(Get-Location)" -ForegroundColor Yellow
Write-Host ""

# Create debug log
$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$debugLog = "debug_interactions_$timestamp.txt"

# Function to log debug information
function Write-DebugLog {
    param($Message, $Color = "White", $Type = "INFO")
    $logEntry = "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss.fff') [$Type] $Message"
    Write-Host $logEntry -ForegroundColor $Color
    Add-Content -Path $debugLog -Value $logEntry
}

# Function to check for program output files
function Monitor-ProgramOutput {
    $outputFiles = @(
        "error.txt",
        "output.txt", 
        "debug_output.txt",
        "console_output*.txt",
        "calibration*.txt",
        "camera*.txt",
        "*.log"
    )
    
    $lastSizes = @{}
    
    while ($true) {
        foreach ($pattern in $outputFiles) {
            $files = Get-ChildItem -Path . -Name $pattern -ErrorAction SilentlyContinue
            foreach ($file in $files) {
                try {
                    $currentSize = (Get-Item $file -ErrorAction SilentlyContinue).Length
                    if ($currentSize -gt 0) {
                        $lastSize = $lastSizes[$file]
                        if (-not $lastSize -or $currentSize -gt $lastSize) {
                            # File has new content
                            $newContent = ""
                            if ($lastSize) {
                                # Read only new content
                                $allContent = Get-Content $file -Raw -ErrorAction SilentlyContinue
                                if ($allContent -and $allContent.Length -gt $lastSize) {
                                    $newContent = $allContent.Substring($lastSize)
                                }
                            } else {
                                # Read entire file
                                $newContent = Get-Content $file -Raw -ErrorAction SilentlyContinue
                            }
                            
                            if ($newContent -and $newContent.Trim()) {
                                Write-DebugLog "New content in $($file):" "Cyan" "FILE"
                                $lines = $newContent -split "`n"
                                foreach ($line in $lines) {
                                    $line = $line.Trim()
                                    if ($line) {
                                        # Analyze content for specific interactions
                                        if ($line -match "calibration|Calibration|CALIBRATION") {
                                            Write-DebugLog "CALIBRATION: $line" "Red" "INTERACTION"
                                        } elseif ($line -match "camera|Camera|CAMERA") {
                                            Write-DebugLog "CAMERA: $line" "Yellow" "HARDWARE"
                                        } elseif ($line -match "click|Click|CLICK|button|Button|pressed|Pressed") {
                                            Write-DebugLog "USER ACTION: $line" "Green" "INTERACTION"
                                        } elseif ($line -match "error|Error|ERROR|fail|Fail|FAIL") {
                                            Write-DebugLog "ERROR: $line" "Red" "ERROR"
                                        } elseif ($line -match "connect|Connect|disconnect|Disconnect") {
                                            Write-DebugLog "CONNECTION: $line" "Magenta" "HARDWARE"
                                        } else {
                                            Write-DebugLog "DEBUG: $line" "White" "DEBUG"
                                        }
                                    }
                                }
                            }
                            $lastSizes[$file] = $currentSize
                        }
                    }
                } catch {
                    # File might be locked, continue
                }
            }
        }
        Start-Sleep -Milliseconds 500
    }
}

# Function to run program with debug output capture
function Start-ProgramWithDebug {
    Write-DebugLog "Starting GoalkeeperAnalysis.exe with debug capture..." "Green" "SYSTEM"
    
    # Clear old output files
    $filesToClear = @("error.txt", "output.txt", "debug_output.txt")
    foreach ($file in $filesToClear) {
        if (Test-Path $file) {
            Clear-Content $file -ErrorAction SilentlyContinue
            Write-DebugLog "Cleared old $file" "Yellow" "SYSTEM"
        }
    }
    
    try {
        # Start the program with output redirection
        $processInfo = New-Object System.Diagnostics.ProcessStartInfo
        $processInfo.FileName = "GoalkeeperAnalysis.exe"
        $processInfo.UseShellExecute = $false
        $processInfo.RedirectStandardOutput = $true
        $processInfo.RedirectStandardError = $true
        $processInfo.CreateNoWindow = $false
        $processInfo.WindowStyle = [System.Diagnostics.ProcessWindowStyle]::Normal
        
        $process = New-Object System.Diagnostics.Process
        $process.StartInfo = $processInfo
        
        # Event handlers for output
        $outputAction = {
            if ($Event.SourceEventArgs.Data) {
                $line = $Event.SourceEventArgs.Data.Trim()
                if ($line) {
                    Add-Content -Path "output.txt" -Value "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss.fff') STDOUT: $line"
                }
            }
        }
        
        $errorAction = {
            if ($Event.SourceEventArgs.Data) {
                $line = $Event.SourceEventArgs.Data.Trim()
                if ($line) {
                    Add-Content -Path "error.txt" -Value "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss.fff') STDERR: $line"
                }
            }
        }
        
        Register-ObjectEvent -InputObject $process -EventName OutputDataReceived -Action $outputAction -SourceIdentifier "OutputHandler"
        Register-ObjectEvent -InputObject $process -EventName ErrorDataReceived -Action $errorAction -SourceIdentifier "ErrorHandler"
        
        $process.Start() | Out-Null
        $process.BeginOutputReadLine()
        $process.BeginErrorReadLine()
        
        Write-DebugLog "Program started with PID: $($process.Id)" "Green" "SYSTEM"
        return $process
        
    } catch {
        Write-DebugLog "Failed to start program: $($_.Exception.Message)" "Red" "ERROR"
        return $null
    }
}

# Function to inject debug hooks (if possible)
function Try-InjectDebugHooks {
    Write-DebugLog "Attempting to inject debug monitoring..." "Yellow" "SYSTEM"
    
    # Try to create a debug configuration file
    $debugConfig = @"
# RemoteEye Debug Configuration
# This file enables debug output for the application
DEBUG_MODE=1
LOG_LEVEL=DEBUG
LOG_FILE=debug_output.txt
LOG_INTERACTIONS=1
LOG_CAMERA_EVENTS=1
LOG_CALIBRATION_EVENTS=1
"@
    
    try {
        $debugConfig | Out-File -FilePath "debug.cfg" -Encoding UTF8
        Write-DebugLog "Created debug configuration file" "Green" "SYSTEM"
    } catch {
        Write-DebugLog "Could not create debug config: $($_.Exception.Message)" "Yellow" "SYSTEM"
    }
    
    # Try to set environment variables for debugging
    try {
        $env:DEBUG = "1"
        $env:VERBOSE = "1"
        $env:LOG_LEVEL = "DEBUG"
        Write-DebugLog "Set debug environment variables" "Green" "SYSTEM"
    } catch {
        Write-DebugLog "Could not set environment variables" "Yellow" "SYSTEM"
    }
}

# Function to monitor Windows Event Log
function Monitor-WindowsEvents {
    try {
        Write-DebugLog "Starting Windows Event Log monitoring..." "Cyan" "SYSTEM"
        
        # Monitor Application and System logs for our program
        $query = "*[System[Provider[@Name='GoalkeeperAnalysis' or @Name='Application Error'] and TimeCreated[timediff(@SystemTime) <= 300000]]]"
        
        while ($true) {
            try {
                $events = Get-WinEvent -FilterXml "<QueryList><Query Id='0' Path='Application'><Select Path='Application'>$query</Select></Query></QueryList>" -ErrorAction SilentlyContinue
                
                foreach ($event in $events) {
                    if ($event.TimeCreated -gt (Get-Date).AddMinutes(-1)) {
                        Write-DebugLog "Windows Event: $($event.LevelDisplayName) - $($event.Message)" "Magenta" "SYSTEM"
                    }
                }
            } catch {
                # No events found or access denied, continue
            }
            
            Start-Sleep -Seconds 10
        }
    } catch {
        Write-DebugLog "Could not monitor Windows events: $($_.Exception.Message)" "Yellow" "SYSTEM"
    }
}

# Function to create a comprehensive monitoring environment
function Start-ComprehensiveMonitoring {
    Write-DebugLog "Setting up comprehensive monitoring environment..." "Green" "SYSTEM"
    
    # Try to inject debug hooks
    Try-InjectDebugHooks
    
    # Check if program is already running
    $existingProcess = Get-Process -Name "GoalkeeperAnalysis" -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne 0 } | Select-Object -First 1
    
    if ($existingProcess) {
        Write-DebugLog "Found existing GoalkeeperAnalysis process (PID: $($existingProcess.Id))" "Yellow" "SYSTEM"
        $process = $existingProcess
    } else {
        # Start the program with debug capture
        $process = Start-ProgramWithDebug
        if (-not $process) {
            Write-DebugLog "Could not start program. Exiting." "Red" "ERROR"
            return
        }
        Start-Sleep -Seconds 3
    }
    
    Write-DebugLog "Starting file output monitoring..." "Cyan" "SYSTEM"
    Write-DebugLog "Monitoring for user interactions and debug output..." "Green" "SYSTEM"
    Write-DebugLog "" "White" "SYSTEM"
    
    # Start background jobs for monitoring
    $fileMonitorJob = Start-Job -ScriptBlock ${function:Monitor-ProgramOutput}
    $eventMonitorJob = Start-Job -ScriptBlock ${function:Monitor-WindowsEvents}
    
    Write-DebugLog "Background monitoring jobs started" "Green" "SYSTEM"
    Write-DebugLog "Press Ctrl+C to stop monitoring" "Yellow" "SYSTEM"
    Write-DebugLog "" "White" "SYSTEM"
    
    try {
        # Main monitoring loop
        while (-not $process.HasExited) {
            # Check for job output
            $fileOutput = Receive-Job -Job $fileMonitorJob -ErrorAction SilentlyContinue
            $eventOutput = Receive-Job -Job $eventMonitorJob -ErrorAction SilentlyContinue
            
            if ($fileOutput) {
                Write-Host $fileOutput
            }
            if ($eventOutput) {
                Write-Host $eventOutput
            }
            
            Start-Sleep -Milliseconds 1000
        }
        
        Write-DebugLog "Program exited. Stopping monitoring." "Yellow" "SYSTEM"
        
    } catch {
        Write-DebugLog "Monitoring interrupted: $($_.Exception.Message)" "Yellow" "SYSTEM"
    } finally {
        # Clean up jobs
        try {
            Stop-Job -Job $fileMonitorJob -ErrorAction SilentlyContinue
            Stop-Job -Job $eventMonitorJob -ErrorAction SilentlyContinue
            Remove-Job -Job $fileMonitorJob -ErrorAction SilentlyContinue
            Remove-Job -Job $eventMonitorJob -ErrorAction SilentlyContinue
        } catch {
            # Ignore cleanup errors
        }
    }
}

Write-DebugLog "Starting debug interaction monitoring..." "Green" "SYSTEM"
Write-DebugLog "Debug log: $debugLog" "Yellow" "SYSTEM"

try {
    if (-not (Test-Path "GoalkeeperAnalysis.exe")) {
        Write-DebugLog "ERROR: GoalkeeperAnalysis.exe not found in current directory" "Red" "ERROR"
        Read-Host "Press Enter to exit"
        exit 1
    }
    
    Start-ComprehensiveMonitoring
    
} catch {
    Write-DebugLog "Error during monitoring: $($_.Exception.Message)" "Red" "ERROR"
} finally {
    Write-DebugLog "Debug interaction monitoring completed" "Green" "SYSTEM"
}

Write-Host "" 
Write-Host "=== Monitoring Summary ===" -ForegroundColor Cyan
Write-Host "Debug log saved to: $debugLog" -ForegroundColor White
Write-Host "" -ForegroundColor Yellow
Write-Host "Monitoring Methods Used:" -ForegroundColor Yellow
Write-Host "- Program output redirection (STDOUT/STDERR)" -ForegroundColor White
Write-Host "- File system monitoring (log files)" -ForegroundColor White
Write-Host "- Windows Event Log monitoring" -ForegroundColor White
Write-Host "- Debug configuration injection" -ForegroundColor White
Write-Host "- Environment variable setup" -ForegroundColor White
Write-Host "" 
Write-Host "Expected Output Types:" -ForegroundColor Yellow
Write-Host "- [INTERACTION] User button clicks and GUI actions" -ForegroundColor Green
Write-Host "- [CALIBRATION] Calibration process messages" -ForegroundColor Red
Write-Host "- [CAMERA] Camera connection/disconnection events" -ForegroundColor Yellow
Write-Host "- [ERROR] Error messages and failures" -ForegroundColor Red
Write-Host "- [DEBUG] General debug information" -ForegroundColor White
Write-Host ""
Read-Host "Press Enter to exit"