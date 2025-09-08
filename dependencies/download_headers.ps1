# Download essential Windows SDK header files
$baseUrl = "https://raw.githubusercontent.com/tpn/winsdk-10/master/Include/10.0.16299.0/ucrt/"
$targetDir = "d:\programme\RemoteEye\dependencies\ucrt\"

# List of essential header files
$headers = @(
    "corecrt.h",
    "crtdbg.h",
    "corecrt_wstdlib.h",
    "corecrt_wstring.h",
    "corecrt_wtime.h",
    "corecrt_stdio_config.h",
    "corecrt_share.h",
    "corecrt_wconio.h",
    "corecrt_wio.h",
    "corecrt_malloc.h",
    "corecrt_memory.h",
    "corecrt_search.h",
    "corecrt_wprocess.h",
    "corecrt_startup.h",
    "errno.h",
    "float.h",
    "limits.h",
    "locale.h",
    "malloc.h",
    "math.h",
    "memory.h",
    "process.h",
    "search.h",
    "setjmp.h",
    "signal.h",
    "stdio.h",
    "stdlib.h",
    "string.h",
    "time.h",
    "wchar.h"
)

foreach ($header in $headers) {
    $url = $baseUrl + $header
    $output = $targetDir + $header
    
    Write-Host "Downloading $header..."
    curl -o $output $url
    if ($LASTEXITCODE -eq 0) {
        Write-Host "Successfully downloaded $header"
    } else {
        Write-Host "Failed to download $header"
    }
}

Write-Host "Download completed!"