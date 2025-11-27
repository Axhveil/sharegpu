# deploy_hardhat.ps1 - Deploy contracts using Hardhat

Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "DEPLOYING TO HARDHAT NETWORK" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "Step 1: Compiling contracts..." -ForegroundColor Yellow
npx hardhat compile
if ($LASTEXITCODE -ne 0) {
    Write-Host "Compilation failed!" -ForegroundColor Red
    exit 1
}
Write-Host "OK - Contracts compiled" -ForegroundColor Green
Write-Host ""

Write-Host "Step 2: Deploying contracts..." -ForegroundColor Yellow
npx hardhat run scripts/deploy_hardhat.js --network localhost
if ($LASTEXITCODE -ne 0) {
    Write-Host "Deployment failed!" -ForegroundColor Red
    Write-Host "Make sure Hardhat network is running: npx hardhat node" -ForegroundColor Yellow
    exit 1
}

Write-Host ""
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "DEPLOYMENT COMPLETE" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host ""

# Update config.json
if (Test-Path "deployment.json") {
    Write-Host "Updating config.json..." -ForegroundColor Yellow
    $deployment = Get-Content "deployment.json" | ConvertFrom-Json
    
    if (Test-Path "config.json") {
        $config = Get-Content "config.json" | ConvertFrom-Json
        $config.contracts.tokenAddress = $deployment.tokenAddress
        $config.contracts.protocolAddress = $deployment.protocolAddress
        $config | ConvertTo-Json -Depth 10 | Out-File -FilePath "config.json" -Encoding UTF8
        Write-Host "OK - config.json updated" -ForegroundColor Green
    }
}

Write-Host ""
Write-Host "Ready to run!" -ForegroundColor Cyan
Write-Host "  1. node worker.js" -ForegroundColor White
Write-Host "  2. node submit_job.js submit 'AI Training' 1 10" -ForegroundColor White
Write-Host ""
