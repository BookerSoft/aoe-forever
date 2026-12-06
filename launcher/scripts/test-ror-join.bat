@echo off
rem Usage: test-ror-join.bat HOST_IP
cd /d "%~dp0"
set WINE_LARGE_ADDRESS_AWARE=1
if "%~1"=="" (echo Usage: test-ror-join.bat HOST_IP & exit /b 1)
aoelobbytest.exe --gamemod ROR --join %1 --name Guest > aoelobbytest-output.txt 2>&1
