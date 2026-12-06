@echo off
cd /d "%~dp0"
aoelobbytest.exe --gamemod ROR --host --name Host > aoelobbytest-output.txt 2>&1
