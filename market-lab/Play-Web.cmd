@echo off
cd /d "%~dp0"
python -B tests\serve.py --open
if errorlevel 1 pause
