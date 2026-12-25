@echo off
setlocal
set "engine=G:\apps\godot\Godot_v4.8-stable_win64.exe"
set "project=%~dp0game"
if not exist "%engine%" (
    echo Open game\project.godot with Godot 4.8 and run neighborhood.tscn with F6.
    pause
    exit /b 1
)
"%engine%" --headless --path "%project%" --import
if errorlevel 1 exit /b 1
start "" "%engine%" --path "%project%" res://neighborhood.tscn
