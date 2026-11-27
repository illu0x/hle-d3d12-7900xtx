@echo off
rem hle-d3d12-7900xtx launcher tuned for RX 6600 (8 GB VRAM) + Ryzen 5 5600 (6C/12T) + 32 GB RAM.
rem Combines hle-d3d12-7900xtx's AMD/CPU renderer ports with:
rem   - VICTORY_OUTPUT=1920x1080 (1280x720 internal = 4x fewer pixels than 4K)
rem     (Change to 1664x936 or 1280x720 below for even more GPU headroom.)
rem   - card memory defaults scaled to the card's budget in code (<= 12 GiB: a fifth of
rem     the budget kept for render targets, texture copies up to 85 %, by-address copies
rem     capped at an eighth); set the VICTORY_ names below only to override them.
rem   - VICTORY_AFFINITY=free (fixes 6-core Ryzen 5600 core-pinning bottleneck)
rem   - Play-8gb-diag.cmd runs this with a log and a RAM/VRAM sampler.
setlocal EnableExtensions DisableDelayedExpansion
cd /d "%~dp0"

if not defined VICTORY_EXE set "VICTORY_EXE=%~dp0target\release\victory.exe"
set "GAME_EXE=c:\games\america\game_scarlett_master.exe"
if not "%~1"=="" set "GAME_EXE=%~1"

if not exist "%VICTORY_EXE%" (
  echo Missing %VICTORY_EXE%. Build with: cargo build --locked --release -p victory
  pause
  exit /b 1
)
if not exist "%GAME_EXE%" (
  echo Missing %GAME_EXE%.
  pause
  exit /b 1
)

rem === Resolution (upstream VICTORY_OUTPUT: 4x fewer pixels than 4K) ===
if not defined VICTORY_OUTPUT set "VICTORY_OUTPUT=1920x1080"

rem === 8 GB VRAM Residency ===
rem Target room and texture share now follow the card's budget (see top);
rem uncomment to force them.
rem set "VICTORY_CARD_ROOM_FOR_TARGETS_MB=1536"
rem set "VICTORY_TEXTURE_ROOM_PERCENT=78"
set "VICTORY_CARD_BUFFERS_MIN_MB=4"
set "VICTORY_CARD_BUFFERS_MB=512"
set "VICTORY_INPLACE=1"
set "VICTORY_INPLACE_MB=1024"
set "VICTORY_TEXTURE_STAGE_MS=80"

rem === 6-Core / 12-Thread Ryzen 5 5600 CPU Threading ===
set "VICTORY_AFFINITY=free"
set "VICTORY_TITLE_PRIORITIES=1"
set "VICTORY_THIN_THREADS=4"
set "VICTORY_UNDER_THREADS=2"
set "VICTORY_LAND_THREADS=2"
set "VICTORY_PIPELINE_WORKERS=4"

rem === hle-d3d12-7900xtx -Tuned Renderer Ports & Pipelining ===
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
set "VICTORY_SHOW_AFTER=1"
set "VICTORY_AMBIENT=0.8"
set "VICTORY_D3D12_DRED=light"
set "VICTORY_SKIP_PIPELINES=none"
set "VICTORY_THIN=1"
set "VICTORY_JOIN_PARTS=16"
set "VICTORY_JOIN_LISTS=96"
set "VICTORY_UPLOAD_AHEAD=1"
set "VICTORY_ROOT_WINDOW_MB=12"
set "VICTORY_WINDOW_KB=1024"
set "VICTORY_PIPELINE_BOOK=1"
set "VICTORY_ASK_EARLY=2"
set "VICTORY_HEAP_SYNC_EARLY=1"
set "VICTORY_POOL_DISCARD=1"
set "VICTORY_FILL_TITLE=1"
set "VICTORY_PARTIAL_DELTA=1"
set "VICTORY_PORT_CONSTANTS=1"
set "VICTORY_PORT_CBV=1"
set "VICTORY_PORT_BUFFERS=1"
set "VICTORY_PORT_DESCRIPTORS=1"
set "VICTORY_PORT_GUARD=1"
set "VICTORY_PRELUDE_POOL=1"
set "VICTORY_SYNC_IN_PLACE=1"
if not defined VICTORY_SOFT_VIEWS set "VICTORY_SOFT_VIEWS=copies"
if not defined VICTORY_SKIP_WC_BACK set "VICTORY_SKIP_WC_BACK=1"
rem RAM: host lists idle 10 s go with their command allocators (default 0 kept
rem 250-320 idle lists for the whole run; 1,490 alive). Set 0 to keep them.
if not defined VICTORY_LIST_POOL_IDLE_S set "VICTORY_LIST_POOL_IDLE_S=10"
if not defined VICTORY_SKIP_BINK set "VICTORY_SKIP_BINK=once"

if not defined VICTORY_LOG if not defined RUST_LOG set "VICTORY_LOG=warn"

rem === Mouse and keyboard (no gamepad needed) ===
if not defined VICTORY_MOUSE set "VICTORY_MOUSE=1"
if not defined VICTORY_MOUSE_SPEED set "VICTORY_MOUSE_SPEED=1500"
echo Controls: WASD move ^| mouse camera (locked; F8 frees it) ^| LMB/RMB triggers ^| MMB right-stick click
echo           Enter=A  Backspace=B  X=X  Y=Y  Q/E bumpers  Z/C triggers  F=left-stick click  H=right-stick click
echo           arrows D-pad  Esc=Menu  Tab=View  IJKL camera keys ^| lower VICTORY_MOUSE_SPEED = faster camera
echo           F3 = performance panel (fps, frame ms, GPU, copies, RAM, VRAM); set VICTORY_PANEL=1 to start with it shown

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\vram-hogs.ps1"
echo Starting hle-d3d12-7900xtx (Series S, %VICTORY_OUTPUT%, 8 GB AMD tuned)...
"%VICTORY_EXE%" run "%GAME_EXE%" --console series-s --execute
set "code=%errorlevel%"
if not "%code%"=="0" (
  echo The game ended with code %code%.
  pause
)
exit /b %code%
