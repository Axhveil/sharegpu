# restart_hardhat.ps1

Write-Host "Checking port 8545..." -ForegroundColor Yellow
$tcp = Test-NetConnection -ComputerName localhost -Port 8545 -InformationLevel Quiet

if ($tcp) {
    Write-Host "Port 8545 is already in use. Stopping existing process..." -ForegroundColor Yellow
    # Try to find what's using it, or just kill node/geth
    Get-Process node -ErrorAction SilentlyContinue | Stop-Process -Force
    Start-Sleep -Seconds 2
}

Write-Host "Starting Hardhat Node..." -ForegroundColor Yellow
$job = Start-Job -ScriptBlock {
    Set-Location $using:PWD
    npx hardhat node
}

Write-Host "Waiting for Hardhat to initialize..." -ForegroundColor Yellow
$retries = 0
while ($retries -lt 20) {
    Start-Sleep -Seconds 2
    $tcp = Test-NetConnection -ComputerName localhost -Port 8545 -InformationLevel Quiet
    if ($tcp) {
        Write-Host "Hardhat is running on port 8545!" -ForegroundColor Green
        break
    }
    Write-Host "." -NoNewline
    $retries++
}

if (-not $tcp) {
    Write-Host "Failed to start Hardhat node." -ForegroundColor Red
    Receive-Job $job
    exit 1
}

Write-Host "Deploying contracts..." -ForegroundColor Yellow
npx hardhat run scripts/deploy_local.js --network localhost

Write-Host "Hardhat restarted and contracts deployed." -ForegroundColor Green
