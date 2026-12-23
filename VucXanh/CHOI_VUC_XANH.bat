@echo off
setlocal EnableExtensions
chcp 65001 >nul

set "PROJECT_DIR=%~dp0"
if "%PROJECT_DIR:~-1%"=="\" set "PROJECT_DIR=%PROJECT_DIR:~0,-1%"

if not exist "%PROJECT_DIR%\project.godot" (
    echo [LOI] Khong tim thay project.godot tai "%PROJECT_DIR%".
    pause
    exit /b 1
)

set "GODOT_EXE="

where godot >nul 2>nul
if %ERRORLEVEL%==0 (
    for /f "delims=" %%I in ('where godot') do (
        set "GODOT_EXE=%%I"
        goto :run_game
    )
)

set "WINGET_GODOT=%LOCALAPPDATA%\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.7.2-stable_win64.exe"
if exist "%WINGET_GODOT%" (
    set "GODOT_EXE=%WINGET_GODOT%"
    goto :run_game
)

for /d %%D in ("%LOCALAPPDATA%\Microsoft\WinGet\Packages\GodotEngine*") do (
    for /r "%%D" %%F in (Godot*win64.exe) do (
        echo "%%~nxF" | findstr /i "console" >nul
        if errorlevel 1 (
            set "GODOT_EXE=%%F"
            goto :run_game
        )
    )
)

echo [LOI] Khong tim thay Godot Engine 4.7.2 tren may.
pause
exit /b 1

:run_game
echo Dang khoi chay VUC XANH (Visual Slice) bang: "%GODOT_EXE%"
start "" "%GODOT_EXE%" --path "%PROJECT_DIR%"
exit /b 0
