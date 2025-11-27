# wait_for_mining.ps1 - Wait for mining to start and then deploy

Write-Host "Waiting for mining to start..." -ForegroundColor Yellow
Write-Host "This may take 30-60 seconds for DAG generation" -ForegroundColor Gray
Write-Host ""

$maxWait = 120  # 2 minutes
$elapsed = 0
$miningStarted = $false

while ($elapsed -lt $maxWait) {
    $body = @{
        jsonrpc = "2.0"
        method = "eth_mining"
        params = @()
        id = 1
    } | ConvertTo-Json
    
    try {
        $response = Invoke-RestMethod -Uri "http://127.0.0.1:8545" -Method Post -Body $body -ContentType "application/json" -ErrorAction SilentlyContinue
        
        if ($response.result -eq $true) {
            $miningStarted = $true
            Write-Host ""
            Write-Host "Mining started!" -ForegroundColor Green
            break
        }
        
        # Check block number
        $blockBody = @{
            jsonrpc = "2.0"
            method = "eth_blockNumber"
            params = @()
            id = 1
        } | ConvertTo-Json
        
        $blockResponse = Invoke-RestMethod -Uri "http://127.0.0.1:8545" -Method Post -Body $blockBody -ContentType "application/json" -ErrorAction SilentlyContinue
        $blockNum = [Convert]::ToInt32($blockResponse.result, 16)
        
        if ($blockNum -gt 0) {
            $miningStarted = $true
            Write-Host ""
            Write-Host "Mining started! (Block: $blockNum)" -ForegroundColor Green
            break
        }
        
        Write-Host "." -NoNewline
        Start-Sleep -Seconds 5
        $elapsed += 5
        
    } catch {
        Write-Host "." -NoNewline
        Start-Sleep -Seconds 5
        $elapsed += 5
    }
}

Write-Host ""
Write-Host ""

if ($miningStarted) {
    Write-Host "Ready to deploy contracts!" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Run: .\deploy_contracts.ps1" -ForegroundColor White
} else {
    Write-Host "Mining did not start within timeout" -ForegroundColor Red
    Write-Host ""
    Write-Host "Try manual mining:" -ForegroundColor Yellow
    Write-Host "  geth attach http://127.0.0.1:8545" -ForegroundColor Gray
    Write-Host "  Then run: miner.start(1)" -ForegroundColor Gray
}

Write-Host ""
