@echo off
rem hle-d3d12-7900xtx SAFE launcher for 8 GB VRAM / RX 6600 (disables experimental renderer ports).
rem Use this if Play-8gb.cmd shows a black screen or missing geometry.
setlocal EnableExtensions DisableDelayedExpansion
cd /d "%~dp0"

set "VICTORY_EXE=%~dp0target\release\victory.exe"
set "GAME_EXE=c:\games\america\game_scarlett_master.exe"
if not "%~1"=="" set "GAME_EXE=%~1"

if not exist "%VICTORY_EXE%" (
  echo Missing %VICTORY_EXE%.
  pause
  exit /b 1
)

rem Base safe settings from scripts\play.ps1 -Safe (no PORT_* / INPLACE / SYNC_IN_PLACE)
set "VICTORY_TEXTURE_NO_WAIT=1"
set "VICTORY_RELAY=2"
set "VICTORY_WIDE_BACK=1"
set "VICTORY_CARD_REHASH_RUNS=1"
set "VICTORY_JOIN_COPIES=1"
set "VICTORY_INDIRECT_WINDOW=1"
set "VICTORY_RELAY_COPY=1"
set "VICTORY_CARD_STEPS=2"
set "VICTORY_INDIRECT_BATCH=2"
set "VICTORY_MAP_THREADS=1"
set "VICTORY_TITLE_PRIORITIES=0"
set "VICTORY_SHOW_AFTER=1"
set "VICTORY_AMBIENT=0.8"
set "VICTORY_D3D12_DRED=light"
set "VICTORY_SKIP_PIPELINES=none"
set "VICTORY_UNDER_WIDE=0"
set "VICTORY_LAND_ECHO=0"
set "VICTORY_POOL_DISCARD=1"
set "VICTORY_PIPELINE_BOOK=1"

rem 8 GB RX 6600 / 6-core caps
set "VICTORY_CARD_BUFFERS_MIN_MB=4"
set "VICTORY_CARD_BUFFERS_MB=256"
set "VICTORY_TEXTURE_ROOM_PERCENT=78"
set "VICTORY_PIPELINE_WORKERS=4"
set "VICTORY_FRAME_INTERVAL_MS=33.333"
if not defined VICTORY_LOG if not defined RUST_LOG set "VICTORY_LOG=warn"

echo Starting hle-d3d12-7900xtx (Series S + 8 GB SAFE mode)...
"%VICTORY_EXE%" run "%GAME_EXE%" --console series-s --execute
set "code=%errorlevel%"
if not "%code%"=="0" (
  echo The game ended with code %code%.
  pause
)
exit /b %code%
