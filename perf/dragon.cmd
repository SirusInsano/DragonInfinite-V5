@echo off
setlocal EnableExtensions EnableDelayedExpansion

rem DragonInfinite V5 performance launcher (4GB/2C/HDD tuned)
set "DRAGON_ROOT=%~dp0"
if "%DRAGON_ROOT:~-1%"=="\" set "DRAGON_ROOT=%DRAGON_ROOT:~0,-1%"
set "ENGINE=%LOCALAPPDATA%\DragonInfinite V5\engine"
set "CLI=%ENGINE%\opencode-cli.exe"

if not exist "%CLI%" (
  "%DRAGON_ROOT%\DragonInfinite.exe" --extract-engine
)
if not exist "%CLI%" (
  echo [DragonInfinite] Nao foi possivel extrair opencode-cli.exe.
  exit /b 1
)

rem XDG roots (Dragon/LarpCode desktop layout)
set "XDG_ROOT=%APPDATA%\DragonInfiniteV5\xdg"
set "XDG_DATA_HOME=%XDG_ROOT%\data"
set "XDG_CONFIG_HOME=%XDG_ROOT%\config"
set "XDG_CACHE_HOME=%XDG_ROOT%\cache"
set "XDG_STATE_HOME=%XDG_ROOT%\state"
for %%D in ("%XDG_DATA_HOME%" "%XDG_CONFIG_HOME%" "%XDG_CACHE_HOME%" "%XDG_STATE_HOME%") do if not exist "%%~D" mkdir "%%~D" >nul 2>&1

rem Low-memory/perf profile (safe defaults for 4GB RAM, 2 logical cores, HDD)
if not defined DRAGON_PERF_MODE set "DRAGON_PERF_MODE=balanced"
if /I "%DRAGON_PERF_MODE%"=="max" (
  set "DRAGON_NODE_MAX_OLD_SPACE=768"
  set "DRAGON_UV_THREADS=2"
  set "DRAGON_NODE_SEMI_SPACE=16"
) else if /I "%DRAGON_PERF_MODE%"=="lowmem" (
  set "DRAGON_NODE_MAX_OLD_SPACE=512"
  set "DRAGON_UV_THREADS=1"
  set "DRAGON_NODE_SEMI_SPACE=8"
) else (
  set "DRAGON_NODE_MAX_OLD_SPACE=640"
  set "DRAGON_UV_THREADS=2"
  set "DRAGON_NODE_SEMI_SPACE=12"
)

rem Node/Bun/V8 memory caps (per-run, does not pollute global user env)
set "NODE_OPTIONS=--max-old-space-size=%DRAGON_NODE_MAX_OLD_SPACE% --max-semi-space-size=%DRAGON_NODE_SEMI_SPACE% --disable-source-maps %NODE_OPTIONS%"
set "UV_THREADPOOL_SIZE=%DRAGON_UV_THREADS%"

rem Reduce background overhead / disk churn
set "NODE_ENV=production"
set "NO_UPDATE_NOTIFIER=1"
set "OPENCODE_DISABLE_AUTOUPDATE=1"
set "OPENCODE_TELEMETRY_DISABLED=1"
set "DO_NOT_TRACK=1"
set "BUN_INSTALL_CACHE_DIR=%XDG_CACHE_HOME%\bun"
set "NPM_CONFIG_CACHE=%XDG_CACHE_HOME%\npm"
set "PIP_CACHE_DIR=%XDG_CACHE_HOME%\pip"
set "TEMP=%XDG_CACHE_HOME%\tmp"
set "TMP=%XDG_CACHE_HOME%\tmp"
if not exist "%TEMP%" mkdir "%TEMP%" >nul 2>&1

rem Optional local perf config overlay (does not overwrite user config)
set "DRAGON_PERF_CONFIG=%DRAGON_ROOT%\dragon.performance.opencode.jsonc"
if exist "%DRAGON_PERF_CONFIG%" if not defined OPENCODE_CONFIG set "OPENCODE_CONFIG=%DRAGON_PERF_CONFIG%"

rem Dependency bins
if exist "%ENGINE%\deps\tor\tor.exe" set "LARPCODE_TOR_BIN=%ENGINE%\deps\tor\tor.exe"
if exist "%ENGINE%\deps\tor\geoip" set "LARPCODE_TOR_GEOIP=%ENGINE%\deps\tor\geoip"
if exist "%ENGINE%\deps\impersonate\curl-impersonate.exe" set "LARPCODE_IMPERSONATE_BIN=%ENGINE%\deps\impersonate\curl-impersonate.exe"
if exist "%DRAGON_ROOT%\deps\whisper" set "GAMBIARRA_WHISPER_DIR=%DRAGON_ROOT%\deps\whisper"

rem Launch
set "DRAGON_ARGS=%*"
"%CLI%" %DRAGON_ARGS%
set "DRAGON_EXIT=%ERRORLEVEL%"
endlocal & exit /b %DRAGON_EXIT%

