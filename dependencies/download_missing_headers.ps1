# Download missing Windows SDK header files
$baseUrl = "https://raw.githubusercontent.com/tpn/winsdk-10/master/Include/10.0.16299.0/ucrt/"
$targetDir = "D:\programme\RemoteEye\dependencies\ucrt\"

# List of missing header files
$headers = @(
    "corecrt_math.h",
    "stdint.h",
    "inttypes.h",
    "stdalign.h",
    "stdbool.h",
    "stdarg.h",
    "stdnoreturn.h",
    "tgmath.h",
    "uchar.h",
    "wctype.h",
    "ctype.h",
    "assert.h",
    "iso646.h"
)

foreach ($header in $headers) {
    $url = $baseUrl + $header
    $output = $targetDir + $header
    
    Write-Host "Downloading $header..."
    Start-Sleep -Milliseconds 500  # Add delay to avoid connection issues
    
    try {
        Invoke-WebRequest -Uri $url -OutFile $output -ErrorAction Stop
        if (Test-Path $output) {
            Write-Host "Successfully downloaded $header"
        } else {
            Write-Host "Failed to download $header - file not created"
        }
    }
    catch {
        Write-Host "Failed to download $header - $($_.Exception.Message)"
    }
}

Write-Host "Download completed!"