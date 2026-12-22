@echo off
rem Imports the project (builds the class cache), then runs headless tests.
if "%GODOT%"=="" set GODOT=godot
"%GODOT%" --headless --path "%~dp0" --import
"%GODOT%" --headless --path "%~dp0" -s tests/run_tests.gd
exit /b %ERRORLEVEL%
