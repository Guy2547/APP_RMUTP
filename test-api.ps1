# ==========================================
#   RMUTP University API - Test Script
# ==========================================
Write-Host "`n[1] GET http://localhost:4000/" -ForegroundColor Cyan
Invoke-WebRequest -Uri "http://localhost:4000/" -Method Get | Select-Object -ExpandProperty Content

Write-Host "`n[2] GET http://localhost:4000/api/health" -ForegroundColor Cyan
Invoke-WebRequest -Uri "http://localhost:4000/api/health" -Method Get | Select-Object -ExpandProperty Content

Write-Host "`n[3] POST http://localhost:4000/api/auth/login" -ForegroundColor Cyan
$body = @{ email = "test@rmutp.ac.th"; password = "test12345" } | ConvertTo-Json
Invoke-WebRequest -Uri "http://localhost:4000/api/auth/login" -Method Post -Body $body -ContentType "application/json" | Select-Object -ExpandProperty Content

Write-Host "`n==========================================" -ForegroundColor Cyan
Write-Host "   ทดสอบเสร็จสิ้น" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
