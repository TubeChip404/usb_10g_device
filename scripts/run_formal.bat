@echo off
setlocal
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_formal.ps1" %*
exit /b %errorlevel%
