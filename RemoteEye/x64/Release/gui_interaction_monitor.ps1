# GUI Interaction Monitor for RemoteEye
# This script monitors GUI interactions like button clicks in real-time

Add-Type -AssemblyName UIAutomationClient
Add-Type -AssemblyName UIAutomationTypes

Write-Host "=== RemoteEye GUI Interaction Monitor ===" -ForegroundColor Green
Write-Host "This script monitors GUI interactions in real-time" -ForegroundColor Yellow
Write-Host "Working Directory: $(Get-Location)" -ForegroundColor Yellow
Write-Host ""

# Create interaction log
$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$interactionLog = "gui_interactions_$timestamp.txt"

# Function to log interactions
function Write-InteractionLog {
    param($Message, $Color = "White")
    $logEntry = "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss.fff') $Message"
    Write-Host $logEntry -ForegroundColor $Color
    Add-Content -Path $interactionLog -Value $logEntry
}

# Function to find GoalkeeperAnalysis window
function Find-GoalkeeperWindow {
    try {
        $processes = Get-Process -Name "GoalkeeperAnalysis" -ErrorAction SilentlyContinue
        if ($processes) {
            foreach ($proc in $processes) {
                if ($proc.MainWindowHandle -ne [IntPtr]::Zero) {
                    return $proc
                }
            }
        }
    } catch {
        Write-InteractionLog "Error finding window: $($_.Exception.Message)" "Red"
    }
    return $null
}

# Function to monitor window using simple approach
function Monitor-WindowSimple {
    param($Process)
    
    $lastTitle = ""
    $lastWindowState = ""
    
    while (-not $Process.HasExited) {
        try {
            # Refresh process info
            $Process.Refresh()
            
            # Check window title changes
            if ($Process.MainWindowTitle -ne $lastTitle) {
                if ($Process.MainWindowTitle) {
                    Write-InteractionLog "[WINDOW] Title changed to: '$($Process.MainWindowTitle)'" "Cyan"
                    $lastTitle = $Process.MainWindowTitle
                }
            }
            
            # Check if window is active/focused
            $activeWindow = Get-Process | Where-Object { $_.MainWindowHandle -eq (Get-ForegroundWindow) } | Select-Object -First 1
            if ($activeWindow -and $activeWindow.Id -eq $Process.Id) {
                $currentTime = Get-Date
                if (-not $script:lastActiveTime -or ($currentTime - $script:lastActiveTime).TotalSeconds -gt 5) {
                    Write-InteractionLog "[FOCUS] GoalkeeperAnalysis window is active" "Green"
                    $script:lastActiveTime = $currentTime
                }
            }
            
        } catch {
            Write-InteractionLog "Error monitoring window: $($_.Exception.Message)" "Red"
        }
        
        Start-Sleep -Milliseconds 500
    }
}

# Function to get foreground window (requires Windows API)
function Get-ForegroundWindow {
    Add-Type @"
        using System;
        using System.Runtime.InteropServices;
        public class Win32 {
            [DllImport("user32.dll")]
            public static extern IntPtr GetForegroundWindow();
        }
"@
    return [Win32]::GetForegroundWindow()
}

# Function to monitor using file system watcher for log changes
function Monitor-LogFiles {
    $watcher = New-Object System.IO.FileSystemWatcher
    $watcher.Path = Get-Location
    $watcher.Filter = "*.txt"
    $watcher.IncludeSubdirectories = $false
    $watcher.EnableRaisingEvents = $true
    
    $action = {
        $path = $Event.SourceEventArgs.FullPath
        $name = $Event.SourceEventArgs.Name
        $changeType = $Event.SourceEventArgs.ChangeType
        
        if ($name -match "error|output|log" -and $changeType -eq "Changed") {
            Write-InteractionLog "[FILE] Log file updated: $name" "Yellow"
            
            # Try to read new content
            try {
                Start-Sleep -Milliseconds 100  # Wait for file to be released
                $content = Get-Content $path -Tail 5 -ErrorAction SilentlyContinue
                if ($content) {
                    foreach ($line in $content) {
                        if ($line.Trim() -and $line -notmatch "^\s*$") {
                            Write-InteractionLog "[LOG] $line" "White"
                        }
                    }
                }
            } catch {
                # File might be locked, skip
            }
        }
    }
    
    Register-ObjectEvent -InputObject $watcher -EventName "Changed" -Action $action
    return $watcher
}

# Function to monitor using keyboard/mouse hooks (simplified approach)
function Monitor-UserActivity {
    $lastMousePos = [System.Windows.Forms.Cursor]::Position
    $lastClickTime = Get-Date
    
    while ($true) {
        try {
            # Check mouse position changes
            $currentMousePos = [System.Windows.Forms.Cursor]::Position
            if ($currentMousePos -ne $lastMousePos) {
                $process = Find-GoalkeeperWindow
                if ($process) {
                    # Check if mouse is over the GoalkeeperAnalysis window
                    $windowRect = Get-WindowRect $process.MainWindowHandle
                    if ($windowRect -and 
                        $currentMousePos.X -ge $windowRect.Left -and $currentMousePos.X -le $windowRect.Right -and
                        $currentMousePos.Y -ge $windowRect.Top -and $currentMousePos.Y -le $windowRect.Bottom) {
                        
                        $timeSinceLastClick = (Get-Date) - $lastClickTime
                        if ($timeSinceLastClick.TotalMilliseconds -gt 500) {
                            Write-InteractionLog "[MOUSE] Mouse activity over GoalkeeperAnalysis window at ($($currentMousePos.X), $($currentMousePos.Y))" "Magenta"
                            $lastClickTime = Get-Date
                        }
                    }
                }
                $lastMousePos = $currentMousePos
            }
            
        } catch {
            # Ignore errors in mouse monitoring
        }
        
        Start-Sleep -Milliseconds 200
    }
}

# Function to get window rectangle
function Get-WindowRect {
    param($WindowHandle)
    
    try {
        Add-Type @"
            using System;
            using System.Runtime.InteropServices;
            public struct RECT {
                public int Left;
                public int Top;
                public int Right;
                public int Bottom;
            }
            public class Win32Rect {
                [DllImport("user32.dll")]
                public static extern bool GetWindowRect(IntPtr hWnd, out RECT lpRect);
            }
"@
        
        $rect = New-Object RECT
        $result = [Win32Rect]::GetWindowRect($WindowHandle, [ref]$rect)
        if ($result) {
            return $rect
        }
    } catch {
        # Ignore errors
    }
    return $null
}

Write-InteractionLog "Starting GUI interaction monitoring..." "Green"
Write-InteractionLog "Interaction log: $interactionLog" "Yellow"

try {
    # Add Windows Forms for mouse monitoring
    Add-Type -AssemblyName System.Windows.Forms
    
    # Find the GoalkeeperAnalysis process
    $process = Find-GoalkeeperWindow
    
    if (-not $process) {
        Write-InteractionLog "GoalkeeperAnalysis process not found. Starting the program..." "Yellow"
        
        if (Test-Path "GoalkeeperAnalysis.exe") {
            $process = Start-Process -FilePath "GoalkeeperAnalysis.exe" -PassThru -WindowStyle Normal
            Start-Sleep -Seconds 3
            
            # Try to find window again
            $process = Find-GoalkeeperWindow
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
        Write-InteractionLog "Starting file system watcher for log changes..." "Yellow"
        $watcher = Monitor-LogFiles
        
        Write-InteractionLog "Starting window monitoring..." "Yellow"
        Write-InteractionLog "Monitoring GUI interactions. Press Ctrl+C to stop." "Green"
        Write-InteractionLog "" "White"
        
        # Start monitoring in background job
        $job = Start-Job -ScriptBlock {
            param($ProcessId, $LogFile)
            
            function Write-JobLog {
                param($Message)
                $logEntry = "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss.fff') $Message"
                Add-Content -Path $LogFile -Value $logEntry
            }
            
            $proc = Get-Process -Id $ProcessId -ErrorAction SilentlyContinue
            if ($proc) {
                while (-not $proc.HasExited) {
                    $proc.Refresh()
                    
                    # Simple activity detection
                    $cpuBefore = $proc.CPU
                    Start-Sleep -Milliseconds 500
                    $proc.Refresh()
                    $cpuAfter = $proc.CPU
                    
                    if ($cpuAfter -gt $cpuBefore) {
                        Write-JobLog "[ACTIVITY] CPU usage detected - possible user interaction"
                    }
                }
            }
        } -ArgumentList $process.Id, $interactionLog
        
        # Main monitoring loop
        Monitor-WindowSimple $process
        
        # Clean up
        if ($job) {
            Stop-Job $job
            Remove-Job $job
        }
        
        if ($watcher) {
            $watcher.EnableRaisingEvents = $false
            $watcher.Dispose()
        }
        
        Write-InteractionLog "Process exited. Monitoring stopped." "Yellow"
        
    } else {
        Write-InteractionLog "Could not find or start GoalkeeperAnalysis process" "Red"
    }
    
} catch {
    Write-InteractionLog "Error during monitoring: $($_.Exception.Message)" "Red"
    Write-InteractionLog "Stack trace: $($_.Exception.StackTrace)" "Red"
}

Write-InteractionLog "GUI interaction monitoring completed" "Green"

Write-Host "" 
Write-Host "=== Monitoring Summary ===" -ForegroundColor Cyan
Write-Host "Interaction log saved to: $interactionLog" -ForegroundColor White
Write-Host "Note: This script provides basic interaction detection." -ForegroundColor Yellow
Write-Host "For detailed button click detection, the application would need" -ForegroundColor Yellow
Write-Host "to be modified to output interaction logs directly." -ForegroundColor Yellow
Write-Host ""
Read-Host "Press Enter to exit"