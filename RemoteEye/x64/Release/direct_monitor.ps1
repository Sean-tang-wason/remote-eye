# Direct RemoteEye Monitor Script - Captures console output directly

Write-Host "=== RemoteEye Direct Monitor ===" -ForegroundColor Green
Write-Host "Working Directory: $(Get-Location)" -ForegroundColor Yellow
Write-Host "This script will run the program and capture all console output" -ForegroundColor Yellow
Write-Host ""

# Check if program exists
if (-not (Test-Path "GoalkeeperAnalysis.exe")) {
    Write-Host "ERROR: GoalkeeperAnalysis.exe not found" -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

# Create timestamped log file
$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$logFile = "console_output_$timestamp.txt"

Write-Host "Starting program with console output capture..." -ForegroundColor Green
Write-Host "Log file: $logFile" -ForegroundColor Yellow
Write-Host "" 

try {
    # Method 1: Use Start-Process with output redirection
    Write-Host "[INFO] Starting GoalkeeperAnalysis.exe..." -ForegroundColor Cyan
    
    # Create a temporary batch file to capture output
    $batchFile = "temp_run_$timestamp.bat"
    $batchContent = @"
@echo off
echo Starting GoalkeeperAnalysis.exe at %date% %time%
GoalkeeperAnalysis.exe 2>&1
echo Program finished with exit code: %errorlevel%
"@
    
    Set-Content -Path $batchFile -Value $batchContent
    
    # Run the batch file and capture output
    $output = & cmd.exe /c $batchFile 2>&1
    
    # Display and log output
    foreach ($line in $output) {
        $lineStr = $line.ToString()
        
        # Color code different types of messages
        if ($lineStr -match "error|Error|ERROR|exception|Exception|EXCEPTION") {
            Write-Host "[ERROR] $lineStr" -ForegroundColor Red
        } elseif ($lineStr -match "warning|Warning|WARN|warn") {
            Write-Host "[WARN] $lineStr" -ForegroundColor Yellow
        } elseif ($lineStr -match "Starting|finished|exit code") {
            Write-Host "[INFO] $lineStr" -ForegroundColor Green
        } else {
            Write-Host "[OUTPUT] $lineStr" -ForegroundColor White
        }
        
        # Log to file
        Add-Content -Path $logFile -Value "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') $lineStr"
    }
    
    # Clean up temporary batch file
    if (Test-Path $batchFile) {
        Remove-Item $batchFile -Force
    }
    
} catch {
    $errorMsg = "Error during execution: $($_.Exception.Message)"
    Write-Host $errorMsg -ForegroundColor Red
    Add-Content -Path $logFile -Value "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') $errorMsg"
}

Write-Host ""
Write-Host "Execution completed. Log saved to: $logFile" -ForegroundColor Green

# Show log file content if it exists and has content
if (Test-Path $logFile) {
    $logContent = Get-Content $logFile
    if ($logContent) {
        Write-Host ""
        Write-Host "=== Log File Content ===" -ForegroundColor Cyan
        Get-Content $logFile | ForEach-Object {
            if ($_ -match "error|Error|ERROR") {
                Write-Host $_ -ForegroundColor Red
            } elseif ($_ -match "warning|Warning|WARN") {
                Write-Host $_ -ForegroundColor Yellow
            } else {
                Write-Host $_ -ForegroundColor White
            }
        }
    } else {
        Write-Host "Log file is empty - no output was captured" -ForegroundColor Yellow
    }
}

Write-Host ""
Read-Host "Press Enter to exit"