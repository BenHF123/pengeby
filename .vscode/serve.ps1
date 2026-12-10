param(
    [switch]$OpenBrowser
)

$ErrorActionPreference = "Stop"
$root = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path

if ($OpenBrowser) {
    $request = [System.Net.HttpWebRequest]::Create("http://localhost:8080/")
    $request.Timeout = 1500
    $existingResponse = $null
    $isPengebyRunning = $false

    try {
        $existingResponse = $request.GetResponse()
        $reader = New-Object System.IO.StreamReader($existingResponse.GetResponseStream())
        try {
            $isPengebyRunning = $reader.ReadToEnd().Contains("<title>Pengeby da</title>")
        } finally {
            $reader.Dispose()
        }
    } catch [System.Net.WebException] {
        $existingResponse = $_.Exception.Response
    } finally {
        if ($null -ne $existingResponse) {
            $existingResponse.Close()
        }
    }

    if ($isPengebyRunning) {
        Start-Process "http://localhost:8080"
        return
    }
    if ($null -ne $existingResponse) {
        throw "Port 8080 is already serving a different application."
    }
}

$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:8080/")

$contentTypes = @{
    ".css"  = "text/css; charset=utf-8"
    ".html" = "text/html; charset=utf-8"
    ".js"   = "application/javascript; charset=utf-8"
    ".json" = "application/json; charset=utf-8"
    ".jpg"  = "image/jpeg"
    ".jpeg" = "image/jpeg"
    ".mp3"  = "audio/mpeg"
    ".mp4"  = "video/mp4"
    ".png"  = "image/png"
    ".svg"  = "image/svg+xml"
    ".wav"  = "audio/wav"
    ".webp" = "image/webp"
}

Write-Output "Starting Pengeby server..."
$listener.Start()
Write-Output "Pengeby server ready at http://localhost:8080"
if ($OpenBrowser) {
    Start-Process "http://localhost:8080"
}

try {
    while ($listener.IsListening) {
        $context = $listener.GetContext()
        $response = $context.Response

        try {
            if ($context.Request.HttpMethod -ne "GET" -and $context.Request.HttpMethod -ne "HEAD") {
                $response.StatusCode = 405
                $response.Headers.Add("Allow", "GET, HEAD")
                continue
            }

            $relativePath = [Uri]::UnescapeDataString($context.Request.Url.AbsolutePath.TrimStart("/"))
            if ([string]::IsNullOrWhiteSpace($relativePath)) {
                $relativePath = "index.html"
            }

            $filePath = [IO.Path]::GetFullPath((Join-Path $root $relativePath.Replace("/", [IO.Path]::DirectorySeparatorChar)))
            if (-not $filePath.StartsWith($root + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase)) {
                $response.StatusCode = 404
                continue
            }

            if (-not (Test-Path -LiteralPath $filePath -PathType Leaf)) {
                $response.StatusCode = 404
                continue
            }

            $extension = [IO.Path]::GetExtension($filePath).ToLowerInvariant()
            if ($contentTypes.ContainsKey($extension)) {
                $response.ContentType = $contentTypes[$extension]
            } else {
                $response.ContentType = "application/octet-stream"
            }

            $file = [IO.File]::OpenRead($filePath)
            try {
                $response.ContentLength64 = $file.Length
                if ($context.Request.HttpMethod -eq "GET") {
                    $file.CopyTo($response.OutputStream)
                }
            } finally {
                $file.Dispose()
            }
        } catch {
            $exception = $_.Exception
            $clientDisconnected = $false
            while ($null -ne $exception) {
                if ($exception -is [System.Net.HttpListenerException] -and $exception.ErrorCode -in @(64, 995, 1236)) {
                    $clientDisconnected = $true
                    break
                }
                $exception = $exception.InnerException
            }

            if (-not $clientDisconnected) {
                $response.StatusCode = 500
                Write-Warning ("Request failed: " + $_.Exception.Message)
            }
        } finally {
            $response.Close()
        }
    }
} finally {
    $listener.Stop()
    $listener.Close()
}
