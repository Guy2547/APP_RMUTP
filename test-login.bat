@echo off
curl.exe -s -X POST http://localhost:4000/api/auth/login -H "Content-Type: application/json" --data-binary @login.json
echo.