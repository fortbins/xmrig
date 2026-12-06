# logger.ps1
function Write-Log {
    param(
        [string]$Message,
        [ValidateSet("INFO", "WARN", "ERROR")]
        [string]$Level = "INFO"
    )
    $entry = "[{0}] [{1}] {2}" -f (Get-Date -Format "yyyy-MM-dd HH:mm:ss"), $Level, $Message
    [System.IO.File]::AppendAllText($Global:LogFile, $entry + [Environment]::NewLine, [System.Text.UTF8Encoding]::new($false))
}

function Clear-Logs {
    if (Test-Path $Global:LogFile) { Remove-Item $Global:LogFile -Force -ErrorAction SilentlyContinue }
    if (Test-Path $Global:MinerLogFile) { Remove-Item $Global:MinerLogFile -Force -ErrorAction SilentlyContinue }
}