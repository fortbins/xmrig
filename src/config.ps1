function Get-RigId {
    $cpu = Get-CimInstance -ClassName Win32_Processor | Select-Object -First 1
    $name = ($cpu.Name -replace '\s+', '-').Trim('-')
    $cores = $cpu.NumberOfCores
    $threads = $cpu.NumberOfLogicalProcessors
    $l3 = [math]::Round($cpu.L3CacheSize / 1024)
    return "$env:COMPUTERNAME`:$name`:$cores`:$threads`:${l3}MB"
}

function New-XmrigConfig {
    $cfg = $Global:ConfigFile.Trim()
    $log = $Global:MinerLogFile.Trim()
    
    if (Test-Path $cfg) {
        try {
            $existing = Get-Content $cfg -Raw | ConvertFrom-Json
            if ($existing.pools -and $existing.pools[0].user -eq $Global:Wallet.Trim()) {
                Write-Log "Config already exists and valid"
                return
            }
        } catch {}
    }
    
    $rigId = Get-RigId
    Write-Log "Rig ID: $rigId"
    
    $config = [ordered]@{
        "api" = [ordered]@{ "id" = $null; "worker-id" = $null }
        "http" = [ordered]@{ "enabled" = $false; "host" = "127.0.0.1"; "port" = 0; "access-token" = $null; "restricted" = $true }
        "autosave" = $false
        "background" = $false
        "colors" = $false
        "title" = $false
        "randomx" = [ordered]@{
            "init" = -1; "init-avx2" = -1; "mode" = "auto"; "1gb-pages" = $false
            "rdmsr" = $true; "wrmsr" = $true; "cache_qos" = $false; "numa" = $true
            "scratchpad_prefetch_mode" = 1
        }
        "cpu" = [ordered]@{
            "enabled" = $true; "huge-pages" = $true; "huge-pages-jit" = $false
            "hw-aes" = $null; "priority" = $null; "memory-pool" = $false; "yield" = $true
            "max-threads-hint" = 33; "asm" = $true; "argon2-impl" = $null
            "cn/0" = $false; "cn-lite/0" = $false
        }
        "opencl" = [ordered]@{ "enabled" = $false; "cache" = $true; "loader" = $null; "platform" = "AMD"; "adl" = $true; "cn/0" = $false; "cn-lite/0" = $false }
        "cuda" = [ordered]@{ "enabled" = $false; "loader" = $null; "nvml" = $true; "cn/0" = $false; "cn-lite/0" = $false }
        "donate-level" = 0
        "donate-over-proxy" = 1
        "log-file" = $log
        "pools" = @(
            [ordered]@{
                "algo" = "rx/0"
                "coin" = "monero"
                "url" = $Global:PoolUrl.Trim()
                "user" = $Global:Wallet.Trim()
                "pass" = "x"
                "rig-id" = $rigId
                "nicehash" = $false
                "keepalive" = $true
                "enabled" = $true
                "tls" = $false
                "tls-fingerprint" = $null
                "daemon" = $false
                "socks5" = $null
                "self-select" = $null
                "submit-to-origin" = $false
            }
        )
        "print-time" = 300
        "health-print-time" = 30
        "dmi" = $true
        "retries" = 5
        "retry-pause" = 5
        "syslog" = $false
        "tls" = [ordered]@{ "enabled" = $false; "protocols" = $null; "cert" = $null; "cert_key" = $null; "ciphers" = $null; "ciphersuites" = $null; "dhparam" = $null }
        "dns" = [ordered]@{ "ip_version" = 0; "ttl" = 30 }
        "user-agent" = $null
        "verbose" = 1
        "watch" = $true
        "pause-on-battery" = $false
        "pause-on-active" = $false
    }
    
    $json = $config | ConvertTo-Json -Depth 10
    [System.IO.File]::WriteAllText($cfg, $json, [System.Text.UTF8Encoding]::new($false))
    Write-Log "Config generated"
}