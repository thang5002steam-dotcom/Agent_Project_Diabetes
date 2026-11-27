@echo off
chcp 65001 >nul
cd /d "%~dp0"
echo ============================================================
echo   Khoi dong Giao dien Web DiaCare AI (http://127.0.0.1:8080)
echo ============================================================
".\.venv\Scripts\python.exe" -m uvicorn medical_core.api_server:app --host 127.0.0.1 --port 8080 --reload
pause
