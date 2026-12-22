@echo off
rem Launch Diabeavers. Set GODOT to your Godot exe if it isn't on PATH.
rem The import step picks up new models, music and fonts you dropped in assets/.
if "%GODOT%"=="" set GODOT=godot
"%GODOT%" --headless --path "%~dp0" --import >nul 2>&1
"%GODOT%" --path "%~dp0"
