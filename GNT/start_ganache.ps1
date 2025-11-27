# start_ganache.ps1

Write-Host "Stopping existing node processes..."
Get-Process node -ErrorAction SilentlyContinue | Stop-Process -Force

Write-Host "Starting Ganache..."
# Start Ganache in a new window
# Default: Port 8545, Chain ID 1337
Start-Process powershell -ArgumentList "-NoExit", "-Command", "npx ganache --wallet.totalAccounts 10 --chain.chainId 1337 --server.port 8545 --miner.blockTime 0" -WindowStyle Normal

Write-Host "Waiting for Ganache to start (5s)..."
Start-Sleep -Seconds 5

Write-Host "Ganache should be running in the other window."
Write-Host "You can now run: node scripts/deploy_ganache.js"
