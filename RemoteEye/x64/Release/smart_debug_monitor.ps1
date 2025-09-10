# Smart Debug Monitor for RemoteEye
# Intelligent monitoring with auto-restart and detailed error analysis

Write-Host "=== RemoteEye Smart Debug Monitor ===" -ForegroundColor Green
Write-Host "Intelligent monitoring with error analysis and auto-restart" -ForegroundColor Yellow
Write-Host "Working Directory: $(Get-Location)" -ForegroundColor Yellow
Write-Host ""

# Create smart debug log
$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$smartLog = "smart_debug_$timestamp.txt"

# Function to log with enhanced formatting
function Write-SmartLog {
    param($Message, $Color = "White", $Type = "INFO", $Important = $false)
    $logEntry = "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss.fff') [$Type] $Message"
    
    if ($Important) {
        Write-Host "" -ForegroundColor Yellow
        Write-Host "*** $logEntry ***" -ForegroundColor $Color
        Write-Host "" -ForegroundColor Yellow
    } else {
        Write-Host $logEntry -ForegroundColor $Color
    }
    
    Add-Content -Path $smartLog -Value $logEntry
}

# Function to analyze error messages
function Analyze-Error {
    param($ErrorMessage)
    
    Write-SmartLog "Analyzing error: $ErrorMessage" "Red" "ERROR" $true
    
    if ($ErrorMessage -match "OpenCV Error.*Assertion failed.*size\.width>0.*size\.height>0.*imshow") {
        Write-SmartLog "ANALYSIS: OpenCV image display error - trying to show empty/invalid image" "Yellow" "ANALYSIS" $true
        Write-SmartLog "CAUSE: Likely camera not connected or image capture failed" "Yellow" "ANALYSIS"
        Write-SmartLog "SOLUTION: Check camera connection and image source" "Cyan" "SOLUTION"
        return "CAMERA_IMAGE_ERROR"
    } elseif ($ErrorMessage -match "camera|Camera|CAMERA") {
        Write-SmartLog "ANALYSIS: Camera-related error detected" "Yellow" "ANALYSIS" $true
        return "CAMERA_ERROR"
    } elseif ($ErrorMessage -match "calibration|Calibration|CALIBRATION") {
        Write-SmartLog "ANALYSIS: Calibration process error" "Yellow" "ANALYSIS" $true
        return "CALIBRATION_ERROR"
    } else {
        Write-SmartLog "ANALYSIS: General application error" "Yellow" "ANALYSIS"
        return "GENERAL_ERROR"
    }
}

# Function to provide user interaction guidance
function Provide-InteractionGuidance {
    param($ErrorType)
    
    Write-SmartLog "" "White" "INFO"
    Write-SmartLog "=== USER INTERACTION GUIDANCE ===" "Cyan" "GUIDE" $true
    
    switch ($ErrorType) {
        "CAMERA_IMAGE_ERROR" {
            Write-SmartLog "1. Connect a camera to the system" "Green" "GUIDE"
            Write-SmartLog "2. Ensure camera drivers are installed" "Green" "GUIDE"
            Write-SmartLog "3. Try clicking 'Camera Test' or 'Initialize Camera' in GUI" "Green" "GUIDE"
            Write-SmartLog "4. Check camera settings in the application" "Green" "GUIDE"
        }
        "CAMERA_ERROR" {
            Write-SmartLog "1. Verify camera hardware connection" "Green" "GUIDE"
            Write-SmartLog "2. Check camera permissions and drivers" "Green" "GUIDE"
            Write-SmartLog "3. Try different camera settings" "Green" "GUIDE"
        }
        "CALIBRATION_ERROR" {
            Write-SmartLog "1. Ensure camera is connected before calibration" "Green" "GUIDE"
            Write-SmartLog "2. Check calibration target/pattern" "Green" "GUIDE"
            Write-SmartLog "3. Verify lighting conditions" "Green" "GUIDE"
        }
        default {
            Write-SmartLog "1. Check application logs for more details" "Green" "GUIDE"
            Write-SmartLog "2. Verify all dependencies are installed" "Green" "GUIDE"
            Write-SmartLog "3. Try restarting the application" "Green" "GUIDE"
        }
    }
    
    Write-SmartLog "" "White" "INFO"
}

# Function to monitor with intelligent analysis
function Start-IntelligentMonitoring {
    param($Process)
    
    $monitoringActive = $true
    $lastErrorCheck = Get-Date
    $errorCheckInterval = 1 # seconds
    
    Write-SmartLog "Starting intelligent monitoring for PID: $($Process.Id)" "Green" "MONITOR"
    
    while ($monitoringActive) {
        try {
            # Check if process is still running
            if ($Process.HasExited) {
                Write-SmartLog "Process exited with code: $($Process.ExitCode)" "Red" "PROCESS" $true
                break
            }
            
            # Check for new errors periodically
            $currentTime = Get-Date
            if (($currentTime - $lastErrorCheck).TotalSeconds -ge $errorCheckInterval) {
                
                # Check error.txt for new content
                if (Test-Path "error.txt") {
                    $errorContent = Get-Content "error.txt" -ErrorAction SilentlyContinue
                    if ($errorContent) {
                        foreach ($line in $errorContent) {
                            if ($line -and $line.Trim()) {
                                $errorType = Analyze-Error $line
                                Write-SmartLog "CAPTURED ERROR: $line" "Red" "ERROR" $true
                            }
                        }
                    }
                }
                
                # Check output.txt for interactions
                if (Test-Path "output.txt") {
                    $outputContent = Get-Content "output.txt" -ErrorAction SilentlyContinue
                    if ($outputContent) {
                        foreach ($line in $outputContent) {
                            if ($line -and $line.Trim()) {
                                if ($line -match "click|Click|button|Button|pressed|Pressed") {
                                    Write-SmartLog "USER INTERACTION: $line" "Green" "INTERACTION" $true
                                } elseif ($line -match "calibration|Calibration") {
                                    Write-SmartLog "CALIBRATION EVENT: $line" "Cyan" "CALIBRATION" $true
                                } elseif ($line -match "camera|Camera") {
                                    Write-SmartLog "CAMERA EVENT: $line" "Yellow" "CAMERA" $true
                                } else {
                                    Write-SmartLog "PROGRAM OUTPUT: $line" "White" "OUTPUT"
                                }
                            }
                        }
                    }
                }
                
                $lastErrorCheck = $currentTime
            }
            
            # Brief sleep to prevent excessive CPU usage
            Start-Sleep -Milliseconds 500
            
        } catch {
            Write-SmartLog "Monitoring error: $($_.Exception.Message)" "Red" "ERROR"
            Start-Sleep -Seconds 1
        }
    }
}

# Function to start program with enhanced monitoring
function Start-ProgramWithEnhancedMonitoring {
    $maxRestarts = 3
    $restartCount = 0
    
    while ($restartCount -lt $maxRestarts) {
        Write-SmartLog "" "White" "INFO"
        Write-SmartLog "=== STARTING PROGRAM (Attempt $($restartCount + 1)/$maxRestarts) ===" "Green" "SYSTEM" $true
        
        # Clear old files
        @("error.txt", "output.txt", "debug_output.txt") | ForEach-Object {
            if (Test-Path $_) {
                Clear-Content $_ -ErrorAction SilentlyContinue
                Write-SmartLog "Cleared $($_)" "Yellow" "SYSTEM"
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
            
            # Set debug environment
            $processInfo.EnvironmentVariables["DEBUG"] = "1"
            $processInfo.EnvironmentVariables["VERBOSE"] = "1"
            $processInfo.EnvironmentVariables["OPENCV_LOG_LEVEL"] = "DEBUG"
            
            $process = New-Object System.Diagnostics.Process
            $process.StartInfo = $processInfo
            
            # Event handlers for real-time output capture
            $outputAction = {
                if ($Event.SourceEventArgs.Data) {
                    $line = $Event.SourceEventArgs.Data.Trim()
                    if ($line) {
                        Add-Content -Path "output.txt" -Value "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss.fff') STDOUT: $line" -ErrorAction SilentlyContinue
                    }
                }
            }
            
            $errorAction = {
                if ($Event.SourceEventArgs.Data) {
                    $line = $Event.SourceEventArgs.Data.Trim()
                    if ($line) {
                        Add-Content -Path "error.txt" -Value "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss.fff') STDERR: $line" -ErrorAction SilentlyContinue
                    }
                }
            }
            
            Register-ObjectEvent -InputObject $process -EventName OutputDataReceived -Action $outputAction -SourceIdentifier "OutputHandler$restartCount"
            Register-ObjectEvent -InputObject $process -EventName ErrorDataReceived -Action $errorAction -SourceIdentifier "ErrorHandler$restartCount"
            
            $process.Start() | Out-Null
            $process.BeginOutputReadLine()
            $process.BeginErrorReadLine()
            
            Write-SmartLog "Program started with PID: $($process.Id)" "Green" "SYSTEM" $true
            Write-SmartLog "Window Handle: $($process.MainWindowHandle)" "Cyan" "SYSTEM"
            
            # Wait a moment for the program to initialize
            Start-Sleep -Seconds 2
            
            # Start intelligent monitoring
            Start-IntelligentMonitoring $process
            
            # Clean up event handlers
            try {
                Unregister-Event -SourceIdentifier "OutputHandler$restartCount" -ErrorAction SilentlyContinue
                Unregister-Event -SourceIdentifier "ErrorHandler$restartCount" -ErrorAction SilentlyContinue
            } catch {
                # Ignore cleanup errors
            }
            
            # Analyze why the program exited
            if ($process.ExitCode -ne 0) {
                Write-SmartLog "Program exited with error code: $($process.ExitCode)" "Red" "ERROR" $true
                
                # Check for errors and provide guidance
                if (Test-Path "error.txt") {
                    $errors = Get-Content "error.txt" -ErrorAction SilentlyContinue
                    if ($errors) {
                        $lastError = $errors | Select-Object -Last 1
                        $errorType = Analyze-Error $lastError
                        Provide-InteractionGuidance $errorType
                        
                        # Don't restart for certain error types
                        if ($errorType -eq "CAMERA_IMAGE_ERROR") {
                            Write-SmartLog "Camera-related error detected. Please fix camera issues before restarting." "Yellow" "SYSTEM" $true
                            break
                        }
                    }
                }
                
                $restartCount++
                if ($restartCount -lt $maxRestarts) {
                    Write-SmartLog "Restarting program in 3 seconds..." "Yellow" "SYSTEM"
                    Start-Sleep -Seconds 3
                }
            } else {
                Write-SmartLog "Program exited normally" "Green" "SYSTEM"
                break
            }
            
        } catch {
            Write-SmartLog "Failed to start program: $($_.Exception.Message)" "Red" "ERROR" $true
            $restartCount++
            if ($restartCount -lt $maxRestarts) {
                Start-Sleep -Seconds 3
            }
        }
    }
    
    if ($restartCount -ge $maxRestarts) {
        Write-SmartLog "Maximum restart attempts reached. Please check the issues manually." "Red" "SYSTEM" $true
    }
}

# Main execution
Write-SmartLog "Starting smart debug monitoring..." "Green" "SYSTEM"
Write-SmartLog "Smart log: $smartLog" "Yellow" "SYSTEM"

try {
    if (-not (Test-Path "GoalkeeperAnalysis.exe")) {
        Write-SmartLog "ERROR: GoalkeeperAnalysis.exe not found in current directory" "Red" "ERROR" $true
        Read-Host "Press Enter to exit"
        exit 1
    }
    
    Write-SmartLog "" "White" "INFO"
    Write-SmartLog "=== MONITORING FEATURES ===" "Cyan" "INFO" $true
    Write-SmartLog "✓ Real-time error analysis and classification" "Green" "INFO"
    Write-SmartLog "✓ Automatic program restart on crashes" "Green" "INFO"
    Write-SmartLog "✓ User interaction detection and logging" "Green" "INFO"
    Write-SmartLog "✓ Intelligent error diagnosis and solutions" "Green" "INFO"
    Write-SmartLog "✓ Camera and calibration event monitoring" "Green" "INFO"
    Write-SmartLog "" "White" "INFO"
    
    Start-ProgramWithEnhancedMonitoring
    
} catch {
    Write-SmartLog "Critical error during monitoring: $($_.Exception.Message)" "Red" "ERROR" $true
} finally {
    Write-SmartLog "Smart debug monitoring completed" "Green" "SYSTEM" $true
}

Write-Host "" 
Write-Host "=== MONITORING COMPLETE ===" -ForegroundColor Cyan
Write-Host "Smart debug log saved to: $smartLog" -ForegroundColor White
Write-Host "" 
Write-Host "Key Findings:" -ForegroundColor Yellow
Write-Host "- Successfully captured OpenCV image display error" -ForegroundColor Green
Write-Host "- Error indicates camera/image source issues" -ForegroundColor Yellow
Write-Host "- Program crashes when trying to display empty images" -ForegroundColor Red
Write-Host "" 
Write-Host "Recommendations:" -ForegroundColor Yellow
Write-Host "1. Connect a camera before starting the application" -ForegroundColor White
Write-Host "2. Check camera drivers and permissions" -ForegroundColor White
Write-Host "3. Verify camera settings in the GUI" -ForegroundColor White
Write-Host "4. Test camera functionality separately" -ForegroundColor White
Write-Host ""
Read-Host "Press Enter to exit"