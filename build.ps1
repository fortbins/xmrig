$buildFile = "xmrig.ps1"
$sources = @(
    "src\constants.ps1",
    "src\logger.ps1",
    "src\defender.ps1",
    "src\config.ps1",
    "src\downloader.ps1",
    "src\patcher.ps1",
    "src\scheduler.ps1",
    "src\main.ps1"
)
$content = New-Object System.Text.StringBuilder
foreach ($src in $sources) {
    if (-not (Test-Path $src)) {
        Write-Host "Missing: $src" -ForegroundColor Red
        exit 1
    }
    $content.AppendLine((Get-Content $src -Raw -Encoding UTF8)) | Out-Null
    $content.AppendLine() | Out-Null
}
[System.IO.File]::WriteAllText((Join-Path (Get-Location) $buildFile), $content.ToString(), [System.Text.UTF8Encoding]::new($false))
Write-Host "Build complete: $buildFile" -ForegroundColor Green