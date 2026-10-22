@echo off
setlocal enabledelayedexpansion

:: ===== INPUTS =====
set ROOT_PATH=%1
set OUTPUT_FILE=%2

:: ===== VALIDATION =====
if "%ROOT_PATH%"=="" (
    echo Please provide root folder path.
    exit /b
)

if "%OUTPUT_FILE%"=="" (
    set OUTPUT_FILE=file_list.txt
)

:: ===== CLEAR OUTPUT FILE =====
if exist "%OUTPUT_FILE%" del "%OUTPUT_FILE%"

echo Scanning SQL files in: %ROOT_PATH%
echo Output file: %OUTPUT_FILE%
echo.

:: ===== COLLECT ONLY .SQL FILES WITH FULL PATH =====
for /r "%ROOT_PATH%" %%F in (*.sql) do (
    echo %%F >> "%OUTPUT_FILE%"
)

echo.
echo File list generated successfully!
pause