# complete_reset.ps1 - Complete reset with new accounts

Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "COMPLETE SYSTEM RESET" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "This will:" -ForegroundColor Yellow
Write-Host "  1. Stop all Geth processes" -ForegroundColor Gray
Write-Host "  2. Clear blockchain data" -ForegroundColor Gray
Write-Host "  3. Re-initialize with new genesis" -ForegroundColor Gray
Write-Host "  4. Start nodes with new accounts" -ForegroundColor Gray
Write-Host ""

# Load account info
$accounts = Get-Content "accounts.json" | ConvertFrom-Json
Write-Host "Using accounts:" -ForegroundColor Cyan
Write-Host "  Node1: $($accounts.node1Account)" -ForegroundColor Gray
Write-Host "  Password: $($accounts.password)" -ForegroundColor Gray
Write-Host ""

# Stop Geth
Write-Host "[1/4] Stopping Geth..." -ForegroundColor Yellow
Get-Process geth -ErrorAction SilentlyContinue | Stop-Process -Force
Start-Sleep -Seconds 2
Write-Host "  OK" -ForegroundColor Green
Write-Host ""

# Clear data
Write-Host "[2/4] Clearing blockchain data..." -ForegroundColor Yellow
if (Test-Path "data\node1\geth") {
    Remove-Item -Path "data\node1\geth" -Recurse -Force
}
if (Test-Path "data\node2\geth") {
    Remove-Item -Path "data\node2\geth" -Recurse -Force
}
Write-Host "  OK" -ForegroundColor Green
Write-Host ""

# Re-initialize
Write-Host "[3/4] Re-initializing with new genesis..." -ForegroundColor Yellow
geth --datadir data\node1 init genesis.json 2>&1 | Out-Null
geth --datadir data\node2 init genesis.json 2>&1 | Out-Null
Write-Host "  OK" -ForegroundColor Green
Write-Host ""

# Start nodes
Write-Host "[4/4] Starting nodes..." -ForegroundColor Yellow
Start-Process powershell -ArgumentList "-NoExit", "-Command", ".\start_node1.ps1" -WindowStyle Minimized
Start-Sleep -Seconds 3
Start-Process powershell -ArgumentList "-NoExit", "-Command", ".\start_node2.ps1" -WindowStyle Minimized
Start-Sleep -Seconds 3
Write-Host "  OK" -ForegroundColor Green
Write-Host ""

Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "RESET COMPLETE" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "Nodes are starting..." -ForegroundColor Yellow
Write-Host "Wait 10 seconds, then verify:" -ForegroundColor Yellow
Write-Host "  .\check_status.ps1 -Port 8545" -ForegroundColor Gray
Write-Host ""

Write-Host "Account Details:" -ForegroundColor White
Write-Host "  Address: $($accounts.node1Account)" -ForegroundColor Cyan
Write-Host "  Password: $($accounts.password)" -ForegroundColor Cyan
Write-Host "  Password File: $($accounts.passwordFile)" -ForegroundColor Cyan
Write-Host ""
