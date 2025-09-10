# RemoteEye 程序启动和错误监控脚本
# 同时启动程序和错误监控

param(
    [string]$ProgramArgs = ""
)

Write-Host "=== RemoteEye 程序启动和监控 ===" -ForegroundColor Green
Write-Host "工作目录: $(Get-Location)" -ForegroundColor Yellow
Write-Host ""

# 检查程序是否存在
if (-not (Test-Path "GoalkeeperAnalysis.exe")) {
    Write-Host "错误: 找不到 GoalkeeperAnalysis.exe" -ForegroundColor Red
    exit 1
}

# 创建时间戳
$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"

# 创建日志文件
$errorLog = "error_$timestamp.txt"
$outputLog = "output_$timestamp.txt"

Write-Host "错误日志: $errorLog" -ForegroundColor Yellow
Write-Host "输出日志: $outputLog" -ForegroundColor Yellow
Write-Host ""

try {
    # 启动程序并重定向输出
    Write-Host "启动 GoalkeeperAnalysis.exe..." -ForegroundColor Green
    
    $processArgs = @{
        FilePath = ".\GoalkeeperAnalysis.exe"
        RedirectStandardOutput = $outputLog
        RedirectStandardError = $errorLog
        NoNewWindow = $true
        PassThru = $true
    }
    
    if ($ProgramArgs) {
        $processArgs.ArgumentList = $ProgramArgs
    }
    
    $process = Start-Process @processArgs
    
    Write-Host "程序已启动 (PID: $($process.Id))" -ForegroundColor Green
    Write-Host "开始监控错误输出..." -ForegroundColor Yellow
    Write-Host "按 Ctrl+C 停止监控和程序" -ForegroundColor Yellow
    Write-Host ""
    
    # 监控错误输出
    $errorJob = Start-Job -ScriptBlock {
        param($errorFile)
        Get-Content $errorFile -Wait -Tail 0 | ForEach-Object {
            "[ERROR] $(Get-Date -Format 'HH:mm:ss') $($_)"
        }
    } -ArgumentList $errorLog
    
    # 监控标准输出
    $outputJob = Start-Job -ScriptBlock {
        param($outputFile)
        Get-Content $outputFile -Wait -Tail 0 | ForEach-Object {
            "[OUTPUT] $(Get-Date -Format 'HH:mm:ss') $($_)"
        }
    } -ArgumentList $outputLog
    
    # 实时显示输出
    while (-not $process.HasExited) {
        # 显示错误输出
        $errorOutput = Receive-Job $errorJob -ErrorAction SilentlyContinue
        if ($errorOutput) {
            $errorOutput | ForEach-Object {
                Write-Host $_ -ForegroundColor Red
            }
        }
        
        # 显示标准输出
        $standardOutput = Receive-Job $outputJob -ErrorAction SilentlyContinue
        if ($standardOutput) {
            $standardOutput | ForEach-Object {
                if ($_ -match "warning|Warning|WARN") {
                    Write-Host $_ -ForegroundColor Yellow
                } else {
                    Write-Host $_ -ForegroundColor White
                }
            }
        }
        
        Start-Sleep -Milliseconds 200
    }
    
    Write-Host "\n程序已退出，退出代码: $($process.ExitCode)" -ForegroundColor $(if ($process.ExitCode -eq 0) { 'Green' } else { 'Red' })
    
} catch {
    Write-Host "发生错误: $($_.Exception.Message)" -ForegroundColor Red
} finally {
    # 清理
    if ($process -and -not $process.HasExited) {
        Write-Host "\n正在停止程序..." -ForegroundColor Yellow
        $process.Kill()
        $process.WaitForExit(5000)
    }
    
    if ($errorJob) { Stop-Job $errorJob; Remove-Job $errorJob }
    if ($outputJob) { Stop-Job $outputJob; Remove-Job $outputJob }
    
    Write-Host "监控已停止" -ForegroundColor Yellow
}

Write-Host "\n日志文件已保存:" -ForegroundColor Green
Write-Host "  错误日志: $errorLog" -ForegroundColor White
Write-Host "  输出日志: $outputLog" -ForegroundColor White