# deploy_contracts.ps1 - Simple contract deployment script
# This script deploys both token and protocol contracts

Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "DEPLOYING SMART CONTRACTS" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host ""

# Step 1: Check if node is running
Write-Host "[1/4] Checking Blockchain..." -ForegroundColor Yellow
$body = @{
    jsonrpc = "2.0"
    method = "eth_blockNumber"
    params = @()
    id = 1
} | ConvertTo-Json

try {
    $response = Invoke-RestMethod -Uri "http://127.0.0.1:8545" -Method Post -Body $body -ContentType "application/json" -ErrorAction Stop
    Write-Host "  OK - Blockchain is running" -ForegroundColor Green
} catch {
    Write-Host "  ERROR - Blockchain is not running!" -ForegroundColor Red
    Write-Host "  Please start node1: .\start_node1.ps1" -ForegroundColor Yellow
    exit 1
}

Write-Host ""

# Step 2: Compile contracts
Write-Host "[2/4] Compiling Contracts..." -ForegroundColor Yellow
Write-Host "  Compiling Token..." -ForegroundColor Gray
node scripts/compile_token.js | Out-Null
if ($LASTEXITCODE -eq 0) {
    Write-Host "  OK - Token compiled" -ForegroundColor Green
} else {
    Write-Host "  ERROR - Token compilation failed" -ForegroundColor Red
    exit 1
}

Write-Host "  Compiling Protocol..." -ForegroundColor Gray
node scripts/compile_protocol.js | Out-Null
if ($LASTEXITCODE -eq 0) {
    Write-Host "  OK - Protocol compiled" -ForegroundColor Green
} else {
    Write-Host "  ERROR - Protocol compilation failed" -ForegroundColor Red
    exit 1
}

Write-Host ""

# Step 3: Deploy Token
Write-Host "[3/4] Deploying Token Contract..." -ForegroundColor Yellow
Write-Host "  NOTE: This requires mining to be active" -ForegroundColor Yellow
Write-Host "  If deployment hangs, the blockchain is not mining blocks" -ForegroundColor Yellow
Write-Host ""

$tokenOutput = node scripts/deploy_token_manual.js 2>&1 | Out-String
Write-Host $tokenOutput

if ($tokenOutput -match "deployed to: (0x[a-fA-F0-9]{40})") {
    $tokenAddress = $matches[1]
    Write-Host "  OK - Token deployed successfully!" -ForegroundColor Green
    Write-Host "    Address: $tokenAddress" -ForegroundColor Cyan
} else {
    Write-Host "  ERROR - Token deployment failed" -ForegroundColor Red
    Write-Host "  The blockchain may not be mining. Try:" -ForegroundColor Yellow
    Write-Host "    .\force_mining.ps1" -ForegroundColor Yellow
    exit 1
}

Write-Host ""

# Step 4: Deploy Protocol
Write-Host "[4/4] Deploying Protocol Contract..." -ForegroundColor Yellow
$protocolOutput = node scripts/deploy_protocol.js $tokenAddress 2>&1 | Out-String
Write-Host $protocolOutput

if ($protocolOutput -match "deployed to: (0x[a-fA-F0-9]{40})") {
    $protocolAddress = $matches[1]
    Write-Host "  OK - Protocol deployed successfully!" -ForegroundColor Green
    Write-Host "    Address: $protocolAddress" -ForegroundColor Cyan
} else {
    Write-Host "  ERROR - Protocol deployment failed" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "DEPLOYMENT COMPLETE" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "Contract Addresses:" -ForegroundColor White
Write-Host "  Token:    $tokenAddress" -ForegroundColor Cyan
Write-Host "  Protocol: $protocolAddress" -ForegroundColor Cyan
Write-Host ""

Write-Host "Deployment info saved to: deployment.json" -ForegroundColor Gray
Write-Host ""

Write-Host "Next Steps:" -ForegroundColor White
Write-Host "  1. Run worker: node worker.js" -ForegroundColor Gray
Write-Host "  2. Submit job: node submit_job.js submit test 1 10" -ForegroundColor Gray
Write-Host ""
