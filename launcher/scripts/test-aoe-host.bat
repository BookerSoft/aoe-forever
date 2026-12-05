@echo off
cd /d "%~dp0"
aoelobbytest.exe --gamemod AOE --host --name Host > aoelobbytest-output.txt 2>&1
