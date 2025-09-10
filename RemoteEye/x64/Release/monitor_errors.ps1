# RemoteEye 程序错误监控脚本
# 用于实时显示程序运行中的报错信息

Write-Host "=== RemoteEye 程序错误监控 ===" -ForegroundColor Green
Write-Host "监控目录: $(Get-Location)" -ForegroundColor Yellow
Write-Host "按 Ctrl+C 停止监控" -ForegroundColor Yellow
Write-Host ""

# 创建日志文件（如果不存在）
$logFiles = @("error.txt", "stderr.txt", "debug_output.txt", "output.txt")
foreach ($file in $logFiles) {
    if (-not (Test-Path $file)) {
        New-Item -Path $file -ItemType File -Force | Out-Null
    }
}

# 启动后台作业监控多个日志文件
$jobs = @()

# 监控 error.txt
$jobs += Start-Job -ScriptBlock {
    param($filePath)
    Get-Content $filePath -Wait -Tail 0 | ForEach-Object {
        "[ERROR] $(Get-Date -Format 'HH:mm:ss') $_"
    }
} -ArgumentList "$PWD\error.txt"

# 监控 stderr.txt
$jobs += Start-Job -ScriptBlock {
    param($filePath)
    Get-Content $filePath -Wait -Tail 0 | ForEach-Object {
        "[STDERR] $(Get-Date -Format 'HH:mm:ss') $_"
    }
} -ArgumentList "$PWD\stderr.txt"

# 监控 debug_output.txt
$jobs += Start-Job -ScriptBlock {
    param($filePath)
    Get-Content $filePath -Wait -Tail 0 | ForEach-Object {
        "[DEBUG] $(Get-Date -Format 'HH:mm:ss') $_"
    }
} -ArgumentList "$PWD\debug_output.txt"

try {
    Write-Host "开始监控错误日志..." -ForegroundColor Green
    
    while ($true) {
        # 接收所有作业的输出
        foreach ($job in $jobs) {
            $output = Receive-Job $job -ErrorAction SilentlyContinue
            if ($output) {
                $output | ForEach-Object {
                    if ($_ -match "ERROR|Exception|Error|FATAL") {
                        Write-Host $_ -ForegroundColor Red
                    } elseif ($_ -match "WARNING|Warning|WARN") {
                        Write-Host $_ -ForegroundColor Yellow
                    } else {
                        Write-Host $_ -ForegroundColor White
                    }
                }
            }
        }
        Start-Sleep -Milliseconds 100
    }
} finally {
    # 清理作业
    Write-Host "\n停止监控..." -ForegroundColor Yellow
    $jobs | Stop-Job
    $jobs | Remove-Job
}