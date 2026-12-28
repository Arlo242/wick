@echo off
rem Double-click this to play. It uses the Godot program in C:\arlo\Godot.
set "GODOT=%~dp0..\Godot\Godot_v4.8-stable_win64.exe"
if not exist "%GODOT%" (
  echo Could not find Godot here: %GODOT%
  pause
  exit /b 1
)
start "" "%GODOT%" --path "%~dp0."
