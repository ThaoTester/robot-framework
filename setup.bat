@echo off
echo === Cai dat Robot Framework va Browser Library ===

echo.
echo [1/3] Tao virtual environment...
python -m venv .venv

echo.
echo [2/3] Kich hoat .venv va cai dat packages...
call .venv\Scripts\activate.bat
pip install -r requirements.txt

echo.
echo [3/3] Cai dat Playwright browsers...
rfbrowser init

echo.
echo === Hoan thanh! ===
echo.
echo De chay test, su dung lenh:
echo   .venv\Scripts\activate.bat
echo   robot tests\test_case.robot
echo.
pause
