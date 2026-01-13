@echo off
call .venv\Scripts\activate.bat
robot --test "Select Menu Test" tests\test_case.robot
pause
