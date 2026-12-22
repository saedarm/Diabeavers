@echo off
rem Builds export\Diabeavers.exe. Needs Godot's export templates installed once:
rem Editor > Manage Export Templates > Download and Install.
if "%GODOT%"=="" set GODOT=godot
if not exist "%~dp0export" mkdir "%~dp0export"
"%GODOT%" --headless --path "%~dp0" --import
"%GODOT%" --headless --path "%~dp0" --export-release "Windows Desktop" "%~dp0export\Diabeavers.exe"
