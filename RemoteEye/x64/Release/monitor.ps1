# RemoteEye Error Monitor Script

Write-Host "=== RemoteEye Program Monitor ===" -ForegroundColor Green
Write-Host "Working Directory: $(Get-Location)" -ForegroundColor Yellow
Write-Host "Press Ctrl+C to stop monitoring" -ForegroundColor Yellow
Write-Host ""

# Check if program exists
if (-not (Test-Path "GoalkeeperAnalysis.exe")) {
    Write-Host "ERROR: GoalkeeperAnalysis.exe not found" -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

# Create timestamped log files
$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$errorLog = "error_$timestamp.txt"
$outputLog = "output_$timestamp.txt"

Write-Host "Starting program and monitoring output..." -ForegroundColor Green
Write-Host "Error log: $errorLog" -ForegroundColor Yellow
Write-Host "Output log: $outputLog" -ForegroundColor Yellow
Write-Host ""

try {
    # Start the program
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = "GoalkeeperAnalysis.exe"
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true
    
    $process = [System.Diagnostics.Process]::Start($psi)
    
    Write-Host "Program started (PID: $($process.Id))" -ForegroundColor Green
    Write-Host "Starting real-time monitoring..." -ForegroundColor Yellow
    Write-Host ""
    
    # Monitor output in real-time
    while (-not $process.HasExited) {
        # Check for error output
        if (-not $process.StandardError.EndOfStream) {
            $errorLine = $process.StandardError.ReadLine()
            if ($errorLine) {
                Write-Host "[ERROR] $errorLine" -ForegroundColor Red
                Add-Content -Path $errorLog -Value "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') $errorLine"
            }
        }
        
        # Check for standard output
        if (-not $process.StandardOutput.EndOfStream) {
            $outputLine = $process.StandardOutput.ReadLine()
            if ($outputLine) {
                if ($outputLine -match "warning|Warning|WARN") {
                    Write-Host "[WARN] $outputLine" -ForegroundColor Yellow
                } else {
                    Write-Host "[INFO] $outputLine" -ForegroundColor White
                }
                Add-Content -Path $outputLog -Value "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') $outputLine"
            }
        }
        
        Start-Sleep -Milliseconds 100
    }
    
    $exitCode = $process.ExitCode
    Write-Host ""
    Write-Host "Program exited with code: $exitCode" -ForegroundColor $(if ($exitCode -eq 0) { 'Green' } else { 'Red' })
    
} catch {
    Write-Host "Error during monitoring: $($_.Exception.Message)" -ForegroundColor Red
} finally {
    if ($process -and -not $process.HasExited) {
        Write-Host "Stopping program..." -ForegroundColor Yellow
        $process.Kill()
        $process.WaitForExit(3000)
    }
    if ($process) {
        $process.Dispose()
    }
}

Write-Host ""
Write-Host "Log files saved:" -ForegroundColor Green
Write-Host "  Error log: $errorLog" -ForegroundColor White
Write-Host "  Output log: $outputLog" -ForegroundColor White
Write-Host ""
Read-Host "Press Enter to exit"