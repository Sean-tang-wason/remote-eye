# Simple GUI Interaction Monitor for RemoteEye
# This script provides basic interaction monitoring without complex Windows APIs

Write-Host "=== RemoteEye Simple GUI Monitor ===" -ForegroundColor Green
Write-Host "Monitoring GUI interactions and process activity" -ForegroundColor Yellow
Write-Host "Working Directory: $(Get-Location)" -ForegroundColor Yellow
Write-Host ""

# Create interaction log
$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$interactionLog = "simple_interactions_$timestamp.txt"

# Function to log interactions
function Write-InteractionLog {
    param($Message, $Color = "White")
    $logEntry = "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss.fff') $Message"
    Write-Host $logEntry -ForegroundColor $Color
    Add-Content -Path $interactionLog -Value $logEntry
}

# Function to find GoalkeeperAnalysis process
function Find-GoalkeeperProcess {
    try {
        $processes = Get-Process -Name "GoalkeeperAnalysis" -ErrorAction SilentlyContinue
        return $processes | Where-Object { $_.MainWindowHandle -ne 0 } | Select-Object -First 1
    } catch {
        return $null
    }
}

# Function to monitor process activity
function Monitor-ProcessActivity {
    param($Process)
    
    $lastCPU = 0
    $lastMemory = 0
    $lastThreadCount = 0
    $activityThreshold = 0.1
    
    while (-not $Process.HasExited) {
        try {
            # Refresh process information
            $Process.Refresh()
            
            # Get current metrics
            $currentCPU = $Process.CPU
            $currentMemory = [math]::Round($Process.WorkingSet64 / 1MB, 2)
            $currentThreads = $Process.Threads.Count
            
            # Detect CPU activity (indicates user interaction)
            $cpuDelta = $currentCPU - $lastCPU
            if ($cpuDelta -gt $activityThreshold) {
                Write-InteractionLog "[ACTIVITY] CPU spike detected (+$([math]::Round($cpuDelta, 3))s) - Possible user interaction" "Cyan"
            }
            
            # Detect significant memory changes
            $memoryDelta = $currentMemory - $lastMemory
            if ([math]::Abs($memoryDelta) -gt 5) {
                Write-InteractionLog "[MEMORY] Memory change: $($memoryDelta)MB (now $($currentMemory)MB)" "Yellow"
            }
            
            # Detect thread count changes (can indicate GUI operations)
            if ($currentThreads -ne $lastThreadCount) {
                Write-InteractionLog "[THREADS] Thread count changed: $lastThreadCount -> $currentThreads" "Magenta"
            }
            
            # Check window title changes
            $windowTitle = $Process.MainWindowTitle
            if ($windowTitle -and $windowTitle -ne $script:lastWindowTitle) {
                Write-InteractionLog "[WINDOW] Title changed to: '$windowTitle'" "Green"
                $script:lastWindowTitle = $windowTitle
            }
            
            # Update last values
            $lastCPU = $currentCPU
            $lastMemory = $currentMemory
            $lastThreadCount = $currentThreads
            
        } catch {
            Write-InteractionLog "Error monitoring process: $($_.Exception.Message)" "Red"
        }
        
        Start-Sleep -Milliseconds 250
    }
}

# Function to monitor file system for log changes
function Start-FileWatcher {
    try {
        $watcher = New-Object System.IO.FileSystemWatcher
        $watcher.Path = Get-Location
        $watcher.Filter = "*.txt"
        $watcher.IncludeSubdirectories = $false
        $watcher.EnableRaisingEvents = $true
        
        # Register event handler
        $action = {
            $path = $Event.SourceEventArgs.FullPath
            $name = $Event.SourceEventArgs.Name
            $changeType = $Event.SourceEventArgs.ChangeType
            
            if ($name -match "error|output|log|debug" -and $changeType -eq "Changed") {
                Write-InteractionLog "[FILE] Log file updated: $name" "Yellow"
                
                # Try to read new content
                try {
                    Start-Sleep -Milliseconds 50
                    $newContent = Get-Content $path -Tail 3 -ErrorAction SilentlyContinue
                    if ($newContent) {
                        foreach ($line in $newContent) {
                            if ($line.Trim() -and $line -notmatch "^\s*$") {
                                if ($line -match "calibration|Calibration|CALIBRATION") {
                                    Write-InteractionLog "[CALIBRATION] $line" "Red"
                                } elseif ($line -match "click|Click|CLICK|button|Button|BUTTON") {
                                    Write-InteractionLog "[INTERACTION] $line" "Cyan"
                                } else {
                                    Write-InteractionLog "[LOG] $line" "White"
                                }
                            }
                        }
                    }
                } catch {
                    # File might be locked, ignore
                }
            }
        }
        
        Register-ObjectEvent -InputObject $watcher -EventName "Changed" -Action $action -SourceIdentifier "FileWatcher"
        return $watcher
        
    } catch {
        Write-InteractionLog "Could not start file watcher: $($_.Exception.Message)" "Yellow"
        return $null
    }
}

# Function to simulate interaction detection based on patterns
function Detect-PossibleInteractions {
    param($Process)
    
    $interactionPatterns = @(
        @{ Name = "Calibration"; CPUThreshold = 0.5; Description = "High CPU usage - possible calibration start" },
        @{ Name = "File Operation"; MemoryThreshold = 10; Description = "Memory increase - possible file loading" },
        @{ Name = "UI Update"; ThreadThreshold = 2; Description = "Thread activity - possible UI interaction" }
    )
    
    $baseline = @{
        CPU = $Process.CPU
        Memory = [math]::Round($Process.WorkingSet64 / 1MB, 2)
        Threads = $Process.Threads.Count
    }
    
    Write-InteractionLog "Baseline established - CPU: $($baseline.CPU)s, Memory: $($baseline.Memory)MB, Threads: $($baseline.Threads)" "Green"
    
    $checkInterval = 1000  # milliseconds
    $lastInteractionTime = Get-Date
    
    while (-not $Process.HasExited) {
        try {
            $Process.Refresh()
            
            $current = @{
                CPU = $Process.CPU
                Memory = [math]::Round($Process.WorkingSet64 / 1MB, 2)
                Threads = $Process.Threads.Count
            }
            
            # Check for interaction patterns
            $cpuDelta = $current.CPU - $baseline.CPU
            $memoryDelta = $current.Memory - $baseline.Memory
            $threadDelta = $current.Threads - $baseline.Threads
            
            $timeSinceLastInteraction = (Get-Date) - $lastInteractionTime
            
            # Detect significant changes
            if ($cpuDelta -gt 0.3 -and $timeSinceLastInteraction.TotalSeconds -gt 2) {
                Write-InteractionLog "[DETECTED] Possible user interaction - CPU activity (+$([math]::Round($cpuDelta, 2))s)" "Cyan"
                $lastInteractionTime = Get-Date
                
                # Try to guess what kind of interaction
                if ($cpuDelta -gt 1.0) {
                    Write-InteractionLog "[GUESS] High CPU usage - possibly clicked 'Calibration' or heavy operation" "Red"
                } elseif ($memoryDelta -gt 5) {
                    Write-InteractionLog "[GUESS] Memory increase - possibly loaded file or opened dialog" "Yellow"
                } else {
                    Write-InteractionLog "[GUESS] Moderate activity - possibly clicked button or menu item" "White"
                }
            }
            
            if ([math]::Abs($memoryDelta) -gt 8 -and $timeSinceLastInteraction.TotalSeconds -gt 3) {
                Write-InteractionLog "[DETECTED] Significant memory change ($($memoryDelta)MB) - possible file operation" "Yellow"
                $lastInteractionTime = Get-Date
            }
            
            if ([math]::Abs($threadDelta) -gt 1 -and $timeSinceLastInteraction.TotalSeconds -gt 1) {
                Write-InteractionLog "[DETECTED] Thread count change ($threadDelta) - possible background operation started" "Magenta"
                $lastInteractionTime = Get-Date
            }
            
            # Update baseline gradually
            $baseline.CPU = ($baseline.CPU * 0.9) + ($current.CPU * 0.1)
            $baseline.Memory = ($baseline.Memory * 0.95) + ($current.Memory * 0.05)
            
        } catch {
            Write-InteractionLog "Error in interaction detection: $($_.Exception.Message)" "Red"
        }
        
        Start-Sleep -Milliseconds $checkInterval
    }
}

Write-InteractionLog "Starting simple GUI interaction monitoring..." "Green"
Write-InteractionLog "Interaction log: $interactionLog" "Yellow"

try {
    # Find or start the GoalkeeperAnalysis process
    $process = Find-GoalkeeperProcess
    
    if (-not $process) {
        Write-InteractionLog "GoalkeeperAnalysis process not found. Starting the program..." "Yellow"
        
        if (Test-Path "GoalkeeperAnalysis.exe") {
            $process = Start-Process -FilePath "GoalkeeperAnalysis.exe" -PassThru -WindowStyle Normal
            Start-Sleep -Seconds 3
            
            # Try to find the process again
            $process = Find-GoalkeeperProcess
        } else {
            Write-InteractionLog "ERROR: GoalkeeperAnalysis.exe not found" "Red"
            Read-Host "Press Enter to exit"
            exit 1
        }
    }
    
    if ($process) {
        Write-InteractionLog "Found GoalkeeperAnalysis process (PID: $($process.Id))" "Green"
        Write-InteractionLog "Window Title: '$($process.MainWindowTitle)'" "Cyan"
        
        # Start file system watcher
        Write-InteractionLog "Starting file system watcher..." "Yellow"
        $watcher = Start-FileWatcher
        
        Write-InteractionLog "Starting interaction detection..." "Yellow"
        Write-InteractionLog "Monitoring for user interactions. Press Ctrl+C to stop." "Green"
        Write-InteractionLog "" "White"
        
        # Initialize tracking variables
        $script:lastWindowTitle = $process.MainWindowTitle
        
        # Start monitoring
        Detect-PossibleInteractions $process
        
        Write-InteractionLog "Process exited. Monitoring stopped." "Yellow"
        
    } else {
        Write-InteractionLog "Could not find or start GoalkeeperAnalysis process" "Red"
    }
    
} catch {
    Write-InteractionLog "Error during monitoring: $($_.Exception.Message)" "Red"
} finally {
    # Clean up file watcher
    try {
        if ($watcher) {
            $watcher.EnableRaisingEvents = $false
            $watcher.Dispose()
        }
        Unregister-Event -SourceIdentifier "FileWatcher" -ErrorAction SilentlyContinue
    } catch {
        # Ignore cleanup errors
    }
}

Write-InteractionLog "Simple GUI interaction monitoring completed" "Green"

Write-Host "" 
Write-Host "=== Monitoring Summary ===" -ForegroundColor Cyan
Write-Host "Interaction log saved to: $interactionLog" -ForegroundColor White
Write-Host "" -ForegroundColor Yellow
Write-Host "Detection Methods Used:" -ForegroundColor Yellow
Write-Host "- CPU usage spikes (indicates processing/interaction)" -ForegroundColor White
Write-Host "- Memory changes (file operations, dialog opening)" -ForegroundColor White
Write-Host "- Thread count changes (background operations)" -ForegroundColor White
Write-Host "- File system monitoring (log file updates)" -ForegroundColor White
Write-Host "- Window title changes" -ForegroundColor White
Write-Host "" 
Write-Host "Note: This provides indirect interaction detection." -ForegroundColor Yellow
Write-Host "For exact button click detection, the application" -ForegroundColor Yellow
Write-Host "would need to be modified to log interactions directly." -ForegroundColor Yellow
Write-Host ""
Read-Host "Press Enter to exit"