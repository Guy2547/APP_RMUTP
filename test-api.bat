@echo off
echo ==========================================
echo   RMUTP University API - Test Script
echo ==========================================
echo.

echo [1] ทดสอบ GET http://localhost:4000/
curl.exe -s http://localhost:4000/ | curl.exe -G --data-urlencode json@- http://127.0.0.1:1 > nul 2>&1
curl.exe -s http://localhost:4000/
echo.
echo.

echo [2] ทดสอบ GET http://localhost:4000/api/health
curl.exe -s http://localhost:4000/api/health
echo.
echo.

echo [3] ทดสอบ POST http://localhost:4000/api/auth/login
curl.exe -s -X POST http://localhost:4000/api/auth/login ^
  -H "Content-Type: application/json" ^
  -d "{\"email\":\"test@rmutp.ac.th\",\"password\":\"test12345\"}"
echo.
echo.

echo ==========================================
echo   ทดสอบเสร็จสิ้น
echo ==========================================
pause
