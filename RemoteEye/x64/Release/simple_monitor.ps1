# 简单的RemoteEye错误监控脚本

Write-Host "=== RemoteEye 程序监控 ===" -ForegroundColor Green
Write-Host "工作目录: $(Get-Location)" -ForegroundColor Yellow
Write-Host "按 Ctrl+C 停止监控" -ForegroundColor Yellow
Write-Host ""

# 检查程序是否存在
if (-not (Test-Path "GoalkeeperAnalysis.exe")) {
    Write-Host "错误: 找不到 GoalkeeperAnalysis.exe" -ForegroundColor Red
    Read-Host "按回车键退出"
    exit 1
}

# 创建时间戳日志文件
$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$errorLog = "runtime_error_$timestamp.txt"
$outputLog = "runtime_output_$timestamp.txt"

Write-Host "启动程序并监控输出..." -ForegroundColor Green
Write-Host "错误日志: $errorLog" -ForegroundColor Yellow
Write-Host "输出日志: $outputLog" -ForegroundColor Yellow
Write-Host ""

try {
    # 启动程序
    $process = Start-Process -FilePath ".\GoalkeeperAnalysis.exe" `
        -RedirectStandardOutput $outputLog `
        -RedirectStandardError $errorLog `
        -NoNewWindow -PassThru
    
    Write-Host "程序已启动 (PID: $($process.Id))" -ForegroundColor Green
    Write-Host "开始实时监控..." -ForegroundColor Yellow
    Write-Host ""
    
    # 监控循环
    $lastErrorSize = 0
    $lastOutputSize = 0
    
    while (-not $process.HasExited) {
        # 检查错误输出
        if (Test-Path $errorLog) {
            $errorContent = Get-Content $errorLog -Raw -ErrorAction SilentlyContinue
            if ($errorContent -and $errorContent.Length -gt $lastErrorSize) {
                $newError = $errorContent.Substring($lastErrorSize)
                if ($newError.Trim()) {
                    Write-Host "[ERROR] $newError" -ForegroundColor Red
                }
                $lastErrorSize = $errorContent.Length
            }
        }
        
        # 检查标准输出
        if (Test-Path $outputLog) {
            $outputContent = Get-Content $outputLog -Raw -ErrorAction SilentlyContinue
            $outputContent = if ($outputContent) { $outputContent } else { "" }
            if ($outputContent.Length -gt $lastOutputSize) {
                $newOutput = $outputContent.Substring($lastOutputSize)
                if ($newOutput.Trim()) {
                    $lines = $newOutput -split "`n"
                    foreach ($line in $lines) {
                        if ($line.Trim()) {
                            if ($line -match "warning|Warning|WARN") {
                                Write-Host "[WARN] $line" -ForegroundColor Yellow
                            } else {
                                Write-Host "[INFO] $line" -ForegroundColor White
                            }
                        }
                    }
                }
                $lastOutputSize = $outputContent.Length
            }
        }
        
        Start-Sleep -Milliseconds 500
    }
    
    $exitCode = $process.ExitCode
    Write-Host ""
    Write-Host "程序已退出，退出代码: $exitCode" -ForegroundColor $(if ($exitCode -eq 0) { 'Green' } else { 'Red' })
    
} catch {
    Write-Host "监控过程中发生错误: $($_.Exception.Message)" -ForegroundColor Red
} finally {
    if ($process -and -not $process.HasExited) {
        Write-Host "正在停止程序..." -ForegroundColor Yellow
        $process.Kill()
        $process.WaitForExit(3000)
    }
}

Write-Host ""
Write-Host "日志文件已保存:" -ForegroundColor Green
Write-Host "  错误日志: $errorLog" -ForegroundColor White
Write-Host "  输出日志: $outputLog" -ForegroundColor White
Write-Host ""
Read-Host "按回车键退出"