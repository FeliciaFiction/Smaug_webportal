@echo off
setlocal
cd /d "%~dp0"

echo Stopping Smaug AI Image Detector servers...

REM Stop llama-server
taskkill /fi "WINDOWTITLE eq Smaug llama-server" /t /f >nul 2>&1
taskkill /im llama-server.exe /f >nul 2>&1

REM Stop the Flask web portal (pythonw running app.py)
powershell -Command "Get-CimInstance Win32_Process -Filter \"Name='pythonw.exe'\" | Where-Object { $_.CommandLine -like '*app.py*' } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force }" >nul 2>&1

echo Servers stopped.
timeout /t 3