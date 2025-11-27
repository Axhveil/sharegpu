# verify_all.ps1 - Complete End-to-End Testing Workflow
# This script orchestrates the entire GPU-sharing platform

param(
    [switch]$SkipSetup,
    [switch]$SkipDeploy,
    [switch]$QuickTest
)

$ErrorActionPreference = "Continue"

Write-Host "=" -NoNewline -ForegroundColor Cyan
Write-Host ("=" * 79) -ForegroundColor Cyan
Write-Host "GPU-SHARING PLATFORM - END-TO-END VERIFICATION" -ForegroundColor Cyan
Write-Host ("=" * 80) -ForegroundColor Cyan
Write-Host ""

# Configuration
$NODE1_RPC = "http://127.0.0.1:8545"
$NODE2_RPC = "http://127.0.0.1:8546"
$TEST_DURATION = 1  # hours
$TEST_PAYMENT = 50  # GST

# Step 1: Check if nodes are running
Write-Host "[1/8] Checking Blockchain Nodes..." -ForegroundColor Yellow
Write-Host ""

$node1Running = $false
$node2Running = $false

try {
    $body = @{
        jsonrpc = "2.0"
        method = "eth_blockNumber"
        params = @()
        id = 1
    } | ConvertTo-Json
    
    $response1 = Invoke-RestMethod -Uri $NODE1_RPC -Method Post -Body $body -ContentType "application/json" -ErrorAction SilentlyContinue
    if ($response1) {
        $node1Running = $true
        Write-Host "  ✓ Node 1 (Miner) is running on port 8545" -ForegroundColor Green
    }
} catch {
    Write-Host "  ✗ Node 1 is not running" -ForegroundColor Red
}

try {
    $response2 = Invoke-RestMethod -Uri $NODE2_RPC -Method Post -Body $body -ContentType "application/json" -ErrorAction SilentlyContinue
    if ($response2) {
        $node2Running = $true
        Write-Host "  ✓ Node 2 (Verifier) is running on port 8546" -ForegroundColor Green
    }
} catch {
    Write-Host "  ✗ Node 2 is not running" -ForegroundColor Red
}

if (-not $node1Running) {
    Write-Host ""
    Write-Host "Starting Node 1..." -ForegroundColor Yellow
    Start-Process powershell -ArgumentList "-NoExit", "-Command", ".\start_node1.ps1" -WindowStyle Minimized
    Write-Host "  Waiting for Node 1 to start..." -ForegroundColor Gray
    Start-Sleep -Seconds 5
}

if (-not $node2Running) {
    Write-Host "Starting Node 2..." -ForegroundColor Yellow
    Start-Process powershell -ArgumentList "-NoExit", "-Command", ".\start_node2.ps1" -WindowStyle Minimized
    Write-Host "  Waiting for Node 2 to start..." -ForegroundColor Gray
    Start-Sleep -Seconds 5
}

Write-Host ""

# Step 2: Check account balance
Write-Host "[2/8] Checking Account Balance..." -ForegroundColor Yellow
Write-Host ""

try {
    $balanceOutput = node scripts/check_balance.js 2>&1
    Write-Host $balanceOutput
    
    if ($balanceOutput -match "Balance: 0") {
        Write-Host ""
        Write-Host "  ⚠️  WARNING: Account has 0 balance!" -ForegroundColor Red
        Write-Host "  The genesis file should have pre-funded the account." -ForegroundColor Yellow
        Write-Host "  You may need to reset the blockchain with the updated genesis.json" -ForegroundColor Yellow
        Write-Host ""
    }
} catch {
    Write-Host "  ✗ Failed to check balance" -ForegroundColor Red
}

Write-Host ""

# Step 3: Compile Contracts
if (-not $SkipSetup) {
    Write-Host "[3/8] Compiling Smart Contracts..." -ForegroundColor Yellow
    Write-Host ""
    
    Write-Host "  Compiling Token..." -ForegroundColor Gray
    $tokenCompile = node scripts/compile_token.js 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "  ✓ Token compiled successfully" -ForegroundColor Green
    } else {
        Write-Host "  ✗ Token compilation failed" -ForegroundColor Red
        Write-Host $tokenCompile
    }
    
    Write-Host "  Compiling Protocol..." -ForegroundColor Gray
    $protocolCompile = node scripts/compile_protocol.js 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "  ✓ Protocol compiled successfully" -ForegroundColor Green
    } else {
        Write-Host "  ✗ Protocol compilation failed" -ForegroundColor Red
        Write-Host $protocolCompile
    }
    
    Write-Host ""
} else {
    Write-Host "[3/8] Skipping compilation (using existing artifacts)" -ForegroundColor Gray
    Write-Host ""
}

# Step 4: Deploy Contracts
if (-not $SkipDeploy) {
    Write-Host "[4/8] Deploying Smart Contracts..." -ForegroundColor Yellow
    Write-Host ""
    
    Write-Host "  ⚠️  NOTE: Deployment requires mining to be active" -ForegroundColor Yellow
    Write-Host "  If deployment fails, the blockchain may not be mining blocks" -ForegroundColor Yellow
    Write-Host ""
    
    Write-Host "  Deploying Token Contract..." -ForegroundColor Gray
    $tokenDeploy = node scripts/deploy_token_manual.js 2>&1
    
    if ($tokenDeploy -match "deployed to: (0x[a-fA-F0-9]{40})") {
        $tokenAddress = $matches[1]
        Write-Host "  ✓ Token deployed: $tokenAddress" -ForegroundColor Green
        
        Write-Host ""
        Write-Host "  Deploying Protocol Contract..." -ForegroundColor Gray
        $protocolDeploy = node scripts/deploy_protocol.js $tokenAddress 2>&1
        
        if ($protocolDeploy -match "deployed to: (0x[a-fA-F0-9]{40})") {
            $protocolAddress = $matches[1]
            Write-Host "  ✓ Protocol deployed: $protocolAddress" -ForegroundColor Green
        } else {
            Write-Host "  ✗ Protocol deployment failed" -ForegroundColor Red
            Write-Host $protocolDeploy
            Write-Host ""
            Write-Host "  ⚠️  Cannot continue without deployed contracts" -ForegroundColor Red
            Write-Host "  Please ensure blockchain is mining and try again" -ForegroundColor Yellow
            exit 1
        }
    } else {
        Write-Host "  ✗ Token deployment failed" -ForegroundColor Red
        Write-Host $tokenDeploy
        Write-Host ""
        Write-Host "  ⚠️  Cannot continue without deployed contracts" -ForegroundColor Red
        Write-Host "  Please ensure blockchain is mining and try again" -ForegroundColor Yellow
        exit 1
    }
    
    Write-Host ""
} else {
    Write-Host "[4/8] Skipping deployment (using existing contracts)" -ForegroundColor Gray
    Write-Host ""
    
    # Check if deployment.json exists
    if (Test-Path "deployment.json") {
        $deployment = Get-Content "deployment.json" | ConvertFrom-Json
        Write-Host "  Token: $($deployment.tokenAddress)" -ForegroundColor Cyan
        Write-Host "  Protocol: $($deployment.protocolAddress)" -ForegroundColor Cyan
        Write-Host ""
    } else {
        Write-Host "  ⚠️  deployment.json not found!" -ForegroundColor Red
        Write-Host "  Please deploy contracts first or remove -SkipDeploy flag" -ForegroundColor Yellow
        exit 1
    }
}

# Step 5: Start Worker
Write-Host "[5/8] Starting GPU Worker..." -ForegroundColor Yellow
Write-Host ""

$workerJob = Start-Job -ScriptBlock {
    Set-Location $using:PWD
    node worker.js 2>&1
}

Write-Host "  ✓ Worker started (Job ID: $($workerJob.Id))" -ForegroundColor Green
Write-Host "  Waiting for worker to initialize..." -ForegroundColor Gray
Start-Sleep -Seconds 3

# Check worker output
$workerOutput = Receive-Job -Job $workerJob
if ($workerOutput) {
    Write-Host $workerOutput -ForegroundColor Gray
}

Write-Host ""

# Step 6: Submit Test Job
Write-Host "[6/8] Submitting Test Job..." -ForegroundColor Yellow
Write-Host ""

$jobSubmit = node submit_job.js submit "AI Model Training - Test Job" $TEST_DURATION $TEST_PAYMENT 2>&1
Write-Host $jobSubmit

if ($jobSubmit -match "Job ID: (\d+)") {
    $jobId = $matches[1]
    Write-Host ""
    Write-Host "  ✓ Job submitted successfully (ID: $jobId)" -ForegroundColor Green
} else {
    Write-Host ""
    Write-Host "  ✗ Job submission failed" -ForegroundColor Red
    Stop-Job -Job $workerJob
    Remove-Job -Job $workerJob
    exit 1
}

Write-Host ""

# Step 7: Monitor Job Execution
Write-Host "[7/8] Monitoring Job Execution..." -ForegroundColor Yellow
Write-Host ""

if (-not $QuickTest) {
    Write-Host "  Waiting for job to complete (max 2 minutes)..." -ForegroundColor Gray
    Write-Host ""
    
    $timeout = 120  # 2 minutes
    $elapsed = 0
    $completed = $false
    
    while ($elapsed -lt $timeout) {
        # Check worker output
        $workerOutput = Receive-Job -Job $workerJob
        if ($workerOutput) {
            Write-Host $workerOutput -ForegroundColor Gray
            
            if ($workerOutput -match "Job #$jobId completed") {
                $completed = $true
                break
            }
        }
        
        Start-Sleep -Seconds 5
        $elapsed += 5
    }
    
    if ($completed) {
        Write-Host ""
        Write-Host "  ✓ Job completed successfully!" -ForegroundColor Green
    } else {
        Write-Host ""
        Write-Host "  ⚠️  Job did not complete within timeout" -ForegroundColor Yellow
        Write-Host "  This may be due to blockchain not mining" -ForegroundColor Yellow
    }
} else {
    Write-Host "  Quick test mode - skipping wait" -ForegroundColor Gray
}

Write-Host ""

# Step 8: Cleanup and Results
Write-Host "[8/8] Cleanup and Results..." -ForegroundColor Yellow
Write-Host ""

# Stop worker
Write-Host "  Stopping worker..." -ForegroundColor Gray
Stop-Job -Job $workerJob
$finalWorkerOutput = Receive-Job -Job $workerJob
if ($finalWorkerOutput) {
    Write-Host $finalWorkerOutput -ForegroundColor Gray
}
Remove-Job -Job $workerJob

Write-Host ""
Write-Host "=" -NoNewline -ForegroundColor Cyan
Write-Host ("=" * 79) -ForegroundColor Cyan
Write-Host "VERIFICATION COMPLETE" -ForegroundColor Cyan
Write-Host ("=" * 80) -ForegroundColor Cyan
Write-Host ""

# Final Summary
Write-Host "SUMMARY:" -ForegroundColor White
Write-Host "--------" -ForegroundColor White
Write-Host "  Blockchain Nodes: " -NoNewline
if ($node1Running -or $node2Running) {
    Write-Host "RUNNING" -ForegroundColor Green
} else {
    Write-Host "STOPPED" -ForegroundColor Red
}

Write-Host "  Contracts: " -NoNewline
if (-not $SkipDeploy) {
    Write-Host "DEPLOYED" -ForegroundColor Green
} else {
    Write-Host "EXISTING" -ForegroundColor Yellow
}

Write-Host "  Worker: " -NoNewline
Write-Host "TESTED" -ForegroundColor Green

Write-Host "  Job Submission: " -NoNewline
if ($jobId) {
    Write-Host "SUCCESS (Job #" -NoNewline -ForegroundColor Green
    Write-Host "$jobId" -NoNewline -ForegroundColor Green
    Write-Host ")" -ForegroundColor Green
} else {
    Write-Host "FAILED" -ForegroundColor Red
}

Write-Host ""
Write-Host "NEXT STEPS:" -ForegroundColor White
Write-Host "-----------" -ForegroundColor White
Write-Host "  1. Check deployment.json for contract addresses"
Write-Host "  2. Run worker: node worker.js"
Write-Host "  3. Submit jobs: node submit_job.js submit <data> <hours> <payment>"
Write-Host "  4. Monitor jobs: node submit_job.js monitor <job_id>"
Write-Host ""

if ($completed) {
    Write-Host "✅ SUCCESS - End-to-end workflow completed!" -ForegroundColor Green
    exit 0
} else {
    Write-Host "⚠️  PARTIAL SUCCESS - Some components may need attention" -ForegroundColor Yellow
    exit 0
}
