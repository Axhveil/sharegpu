# start_hardhat.ps1 - Switch to Hardhat environment

Write-Host "Stopping Geth nodes..." -ForegroundColor Yellow
Get-Process geth -ErrorAction SilentlyContinue | Stop-Process -Force

Write-Host "Starting Hardhat Node..." -ForegroundColor Yellow
# Start Hardhat node in a new window
Start-Process powershell -ArgumentList "-NoExit", "-Command", "npx hardhat node" -WindowStyle Normal

Write-Host "Waiting for Hardhat to start (10s)..." -ForegroundColor Yellow
Start-Sleep -Seconds 10

Write-Host "Deploying contracts..." -ForegroundColor Yellow
npx hardhat run scripts/deploy_local.js --network localhost

Write-Host ""
Write-Host "Hardhat Environment Ready!" -ForegroundColor Green
Write-Host "1. Hardhat node is running in the other window"
Write-Host "2. Contracts deployed and config updated"
Write-Host "3. You can now run 'node worker.js'"
