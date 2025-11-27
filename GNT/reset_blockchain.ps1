# reset_blockchain.ps1 - Complete blockchain reset and restart

Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "BLOCKCHAIN RESET - FRESH START" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host ""

# Step 1: Stop all Geth processes
Write-Host "[1/5] Stopping Geth processes..." -ForegroundColor Yellow
$gethProcesses = Get-Process geth -ErrorAction SilentlyContinue
if ($gethProcesses) {
    $gethProcesses | Stop-Process -Force
    Write-Host "  OK - Stopped $($gethProcesses.Count) Geth process(es)" -ForegroundColor Green
    Start-Sleep -Seconds 2
} else {
    Write-Host "  OK - No Geth processes running" -ForegroundColor Green
}

Write-Host ""

# Step 2: Clear blockchain data
Write-Host "[2/5] Clearing blockchain data..." -ForegroundColor Yellow

if (Test-Path "data\node1\geth") {
    Remove-Item -Path "data\node1\geth" -Recurse -Force
    Write-Host "  OK - Cleared node1 blockchain data" -ForegroundColor Green
} else {
    Write-Host "  OK - Node1 data already clean" -ForegroundColor Green
}

if (Test-Path "data\node2\geth") {
    Remove-Item -Path "data\node2\geth" -Recurse -Force
    Write-Host "  OK - Cleared node2 blockchain data" -ForegroundColor Green
} else {
    Write-Host "  OK - Node2 data already clean" -ForegroundColor Green
}

Write-Host ""

# Step 3: Re-initialize nodes
Write-Host "[3/5] Re-initializing nodes with genesis..." -ForegroundColor Yellow

Write-Host "  Initializing node1..." -ForegroundColor Gray
geth --datadir data\node1 init genesis.json 2>&1 | Out-Null
if ($LASTEXITCODE -eq 0) {
    Write-Host "  OK - Node1 initialized" -ForegroundColor Green
} else {
    Write-Host "  ERROR - Node1 initialization failed" -ForegroundColor Red
    exit 1
}

Write-Host "  Initializing node2..." -ForegroundColor Gray
geth --datadir data\node2 init genesis.json 2>&1 | Out-Null
if ($LASTEXITCODE -eq 0) {
    Write-Host "  OK - Node2 initialized" -ForegroundColor Green
} else {
    Write-Host "  ERROR - Node2 initialization failed" -ForegroundColor Red
    exit 1
}

Write-Host ""

# Step 4: Start nodes
Write-Host "[4/5] Starting nodes..." -ForegroundColor Yellow

Write-Host "  Starting node1 (miner)..." -ForegroundColor Gray
Start-Process powershell -ArgumentList "-NoExit", "-Command", ".\start_node1.ps1" -WindowStyle Minimized
Start-Sleep -Seconds 3

Write-Host "  Starting node2 (verifier)..." -ForegroundColor Gray
Start-Process powershell -ArgumentList "-NoExit", "-Command", ".\start_node2.ps1" -WindowStyle Minimized
Start-Sleep -Seconds 3

Write-Host "  OK - Nodes started" -ForegroundColor Green
Write-Host ""

# Step 5: Wait and verify
Write-Host "[5/5] Waiting for nodes to initialize..." -ForegroundColor Yellow
Write-Host "  Waiting 10 seconds..." -ForegroundColor Gray
Start-Sleep -Seconds 10

Write-Host ""
Write-Host "Checking node status..." -ForegroundColor Yellow

$body = @{
    jsonrpc = "2.0"
    method = "eth_blockNumber"
    params = @()
    id = 1
} | ConvertTo-Json

try {
    $response = Invoke-RestMethod -Uri "http://127.0.0.1:8545" -Method Post -Body $body -ContentType "application/json" -ErrorAction Stop
    $blockNum = [Convert]::ToInt32($response.result, 16)
    Write-Host "  OK - Node1 responding (Block: $blockNum)" -ForegroundColor Green
} catch {
    Write-Host "  WARNING - Node1 not responding yet" -ForegroundColor Yellow
    Write-Host "  Give it a few more seconds..." -ForegroundColor Gray
}

Write-Host ""
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "RESET COMPLETE" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "Next Steps:" -ForegroundColor White
Write-Host "  1. Wait 30 seconds for mining to start" -ForegroundColor Gray
Write-Host "  2. Check status: .\check_status.ps1 -Port 8545" -ForegroundColor Gray
Write-Host "  3. Deploy contracts: .\deploy_contracts.ps1" -ForegroundColor Gray
Write-Host ""

Write-Host "NOTE: Mining may take 30-60 seconds to start" -ForegroundColor Yellow
Write-Host "The DAG (Directed Acyclic Graph) needs to be generated first" -ForegroundColor Yellow
Write-Host ""
