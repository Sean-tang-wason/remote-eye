# Check RemoteEye Log Files Script

Write-Host "=== RemoteEye Log File Checker ===" -ForegroundColor Green
Write-Host ""

# Find the most recent log files
$errorFiles = Get-ChildItem -Path "." -Name "error_*.txt" | Sort-Object LastWriteTime -Descending
$outputFiles = Get-ChildItem -Path "." -Name "output_*.txt" | Sort-Object LastWriteTime -Descending

if ($errorFiles.Count -gt 0) {
    $latestErrorFile = $errorFiles[0]
    Write-Host "Latest Error Log: $latestErrorFile" -ForegroundColor Yellow
    
    if ((Get-Item $latestErrorFile).Length -gt 0) {
        Write-Host "Error Log Content:" -ForegroundColor Red
        Write-Host "==================" -ForegroundColor Red
        Get-Content $latestErrorFile | ForEach-Object {
            Write-Host $_ -ForegroundColor Red
        }
        Write-Host "==================" -ForegroundColor Red
    } else {
        Write-Host "Error log is empty (no errors detected)" -ForegroundColor Green
    }
} else {
    Write-Host "No error log files found" -ForegroundColor Yellow
}

Write-Host ""

if ($outputFiles.Count -gt 0) {
    $latestOutputFile = $outputFiles[0]
    Write-Host "Latest Output Log: $latestOutputFile" -ForegroundColor Yellow
    
    if ((Get-Item $latestOutputFile).Length -gt 0) {
        Write-Host "Output Log Content:" -ForegroundColor White
        Write-Host "==================" -ForegroundColor White
        Get-Content $latestOutputFile | ForEach-Object {
            if ($_ -match "warning|Warning|WARN") {
                Write-Host $_ -ForegroundColor Yellow
            } else {
                Write-Host $_ -ForegroundColor White
            }
        }
        Write-Host "==================" -ForegroundColor White
    } else {
        Write-Host "Output log is empty (no output detected)" -ForegroundColor Yellow
    }
} else {
    Write-Host "No output log files found" -ForegroundColor Yellow
}

Write-Host ""

# Check if program is still running
$processes = Get-Process -Name "GoalkeeperAnalysis" -ErrorAction SilentlyContinue
if ($processes) {
    Write-Host "RemoteEye processes currently running:" -ForegroundColor Green
    $processes | ForEach-Object {
        Write-Host "  PID: $($_.Id), Start Time: $($_.StartTime)" -ForegroundColor White
    }
} else {
    Write-Host "No RemoteEye processes currently running" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "Press Enter to exit" -ForegroundColor Gray
Read-Host