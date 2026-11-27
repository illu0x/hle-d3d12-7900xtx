@echo off
rem Play-8gb.cmd with what is needed to find where RAM and VRAM go:
rem   - the runtime's log at info level (card memory defaults, budget changes,
rem     host memory pressure, frame stats) into diagnostics\runs\run-<time>.log
rem   - VICTORY_CPU_STATS=1 (submitting thread and fills, every 5 s)
rem   - VICTORY_MEM_OWNERS (write-combined / private blocks by owner, every 30 s)
rem   - diagnostics\system\counters.ps1: working set, private bytes, commit,
rem     GPU dedicated and shared memory every 5 s until the game exits, as CSV.
rem Play 5-10 minutes in the world (stand, then walk/drive), quit, then send the
rem newest run-*.log and counters-*.csv from diagnostics\runs.
setlocal EnableExtensions DisableDelayedExpansion
cd /d "%~dp0"

set "RUNS=%~dp0diagnostics\runs"
if not exist "%RUNS%" mkdir "%RUNS%"
for /f %%t in ('powershell -NoProfile -Command "Get-Date -Format yyyyMMdd-HHmmss"') do set "STAMP=%%t"

set "VICTORY_LOG=info"
set "VICTORY_CPU_STATS=1"
rem Performance panel shown from the start (F3 hides it); screenshots carry it.
if not defined VICTORY_PANEL set "VICTORY_PANEL=1"
set "VICTORY_MEM_OWNERS=%RUNS%\owners-%STAMP%.csv"

start "victory counters" /min powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0diagnostics\system\counters.ps1" -UntilExit -Every 5 -Out "%RUNS%"

echo Log: %RUNS%\run-%STAMP%.log
call "%~dp0Play-8gb.cmd" %* 2> "%RUNS%\run-%STAMP%.log"
exit /b %errorlevel%
