# DragonInfinite V5 - Windows low-end performance tuning
# Target: 4GB RAM / 2 logical cores / HDD / Win11
# Run as: powershell -ExecutionPolicy Bypass -File .\optimize-dragon-v5.ps1

$ErrorActionPreference = "SilentlyContinue"
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$xdg = Join-Path $env:APPDATA "DragonInfiniteV5\xdg"
$cache = Join-Path $xdg "cache"
$state = Join-Path $xdg "state"
$tmp = Join-Path $cache "tmp"
$logs = Join-Path $state "logs"

foreach ($d in @($xdg,$cache,$state,$tmp,$logs)) {
  if (!(Test-Path $d)) { New-Item -ItemType Directory -Force -Path $d | Out-Null }
}

# Safe per-user env flags (no global NODE_OPTIONS poisoning; launcher sets NODE_OPTIONS per-run)
[Environment]::SetEnvironmentVariable("DRAGON_PERF_MODE", "balanced", "User")
[Environment]::SetEnvironmentVariable("OPENCODE_DISABLE_AUTOUPDATE", "1", "User")
[Environment]::SetEnvironmentVariable("OPENCODE_TELEMETRY_DISABLED", "1", "User")
[Environment]::SetEnvironmentVariable("NO_UPDATE_NOTIFIER", "1", "User")
[Environment]::SetEnvironmentVariable("DO_NOT_TRACK", "1", "User")
[Environment]::SetEnvironmentVariable("NPM_CONFIG_CACHE", (Join-Path $cache "npm"), "User")
[Environment]::SetEnvironmentVariable("BUN_INSTALL_CACHE_DIR", (Join-Path $cache "bun"), "User")

# Also expose for current session
$env:DRAGON_PERF_MODE = "balanced"
$env:OPENCODE_DISABLE_AUTOUPDATE = "1"
$env:OPENCODE_TELEMETRY_DISABLED = "1"
$env:NO_UPDATE_NOTIFIER = "1"
$env:DO_NOT_TRACK = "1"
$env:NPM_CONFIG_CACHE = (Join-Path $cache "npm")
$env:BUN_INSTALL_CACHE_DIR = (Join-Path $cache "bun")

# Clear Dragon/WebView2/transient caches (safe: cache only)
$targets = @(
  (Join-Path $tmp "*"),
  (Join-Path $cache "bun\*" ),
  (Join-Path $cache "npm\*" ),
  (Join-Path $env:LOCALAPPDATA "DragonInfinite V5\EBWebView\Default\Cache\*"),
  (Join-Path $env:LOCALAPPDATA "DragonInfinite V5\EBWebView\Default\Code Cache\*"),
  (Join-Path $env:LOCALAPPDATA "DragonInfinite V5\EBWebView\Default\GPUCache\*"),
  (Join-Path $env:LOCALAPPDATA "DragonInfinite V5\EBWebView\Default\Service Worker\CacheStorage\*"),
  (Join-Path $env:LOCALAPPDATA "ai.larpcode.desktop.dev\EBWebView\Default\Cache\*"),
  (Join-Path $env:LOCALAPPDATA "ai.larpcode.desktop.dev\EBWebView\Default\Code Cache\*"),
  (Join-Path $env:LOCALAPPDATA "ai.larpcode.desktop.dev\EBWebView\Default\GPUCache\*")
)
foreach ($t in $targets) {
  if (Test-Path (Split-Path $t -Parent)) {
    Remove-Item -Path $t -Recurse -Force -ErrorAction SilentlyContinue
  }
}

# Keep perf overlay next to dragon.cmd (idempotent)
$perfCfg = Join-Path $root "dragon.performance.opencode.jsonc"
if (!(Test-Path $perfCfg)) {
  $json = '{
  "$schema": "https://opencode.ai/config.json",
  "formatter": false,
  "lsp": false,
  "experimental": {
    "disableFileWatcher": true
  },
  "provider": {
    "opencode": {
      "options": {
        "timeout": 120000
      }
    }
  }
}'
  Set-Content -Path $perfCfg -Value $json -Encoding UTF8
}

# Ensure launchers exist (idempotent)
$cmd = Join-Path $root "dragon-maxperf.cmd"
Set-Content -Path $cmd -Value "@echo off
set DRAGON_PERF_MODE=max
call "%~dp0dragon.cmd" %*
" -Encoding ASCII
$cmd2 = Join-Path $root "dragon-lowmem.cmd"
Set-Content -Path $cmd2 -Value "@echo off
set DRAGON_PERF_MODE=lowmem
call "%~dp0dragon.cmd" %*
" -Encoding ASCII

# Show system snapshot
$os = Get-CimInstance Win32_OperatingSystem
$cs = Get-CimInstance Win32_ComputerSystem
$disk = Get-PhysicalDisk | Select-Object FriendlyName,MediaType,BusType,HealthStatus | Format-Table -AutoSize | Out-String
Write-Host "[Dragon V5] Done. Restart terminal/session for User env vars." -ForegroundColor Green
Write-Host ("RAM Total: {0} GB / Free: {1} GB" -f [math]::Round($cs.TotalPhysicalMemory/1GB,2), [math]::Round($os.FreePhysicalMemory/1MB,2))
Write-Host "Launchers: dragon.cmd (balanced), dragon-lowmem.cmd, dragon-maxperf.cmd"
Write-Host "Perf config: dragon.performance.opencode.jsonc"
Write-Host "Disk:"
Write-Host $disk

