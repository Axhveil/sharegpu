# reset_accounts.ps1 - Delete old accounts and create new ones with known password

Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "RESETTING ACCOUNTS" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host ""

# Step 1: Stop any running Geth processes
Write-Host "[1/4] Stopping Geth processes..." -ForegroundColor Yellow
$gethProcesses = Get-Process geth -ErrorAction SilentlyContinue
if ($gethProcesses) {
    $gethProcesses | Stop-Process -Force
    Write-Host "  OK - Stopped Geth" -ForegroundColor Green
    Start-Sleep -Seconds 2
} else {
    Write-Host "  OK - No Geth running" -ForegroundColor Green
}
Write-Host ""

# Step 2: Delete old keystores
Write-Host "[2/4] Deleting old accounts..." -ForegroundColor Yellow
if (Test-Path "data\node1\keystore") {
    Remove-Item -Path "data\node1\keystore\*" -Force
    Write-Host "  OK - Deleted node1 keystore" -ForegroundColor Green
} else {
    Write-Host "  OK - Node1 keystore already empty" -ForegroundColor Green
}

if (Test-Path "data\node2\keystore") {
    Remove-Item -Path "data\node2\keystore\*" -Force
    Write-Host "  OK - Deleted node2 keystore" -ForegroundColor Green
} else {
    Write-Host "  OK - Node2 keystore already empty" -ForegroundColor Green
}
Write-Host ""

# Step 3: Create new password file
Write-Host "[3/4] Creating new password file..." -ForegroundColor Yellow
$newPassword = "password123"
$newPassword | Out-File -FilePath "password.txt" -Encoding ASCII -NoNewline
Write-Host "  OK - Password: $newPassword" -ForegroundColor Green
Write-Host ""

# Step 4: Create new accounts
Write-Host "[4/4] Creating new accounts..." -ForegroundColor Yellow

Write-Host "  Creating account for node1..." -ForegroundColor Gray
$account1Output = geth --datadir data\node1 account new --password password.txt 2>&1 | Out-String
if ($account1Output -match "Public address of the key:\s+(0x[a-fA-F0-9]{40})") {
    $account1 = $matches[1]
    Write-Host "  OK - Node1 account: $account1" -ForegroundColor Green
} else {
    Write-Host "  ERROR - Failed to create node1 account" -ForegroundColor Red
    exit 1
}

Write-Host "  Creating account for node2..." -ForegroundColor Gray
$account2Output = geth --datadir data\node2 account new --password password.txt 2>&1 | Out-String
if ($account2Output -match "Public address of the key:\s+(0x[a-fA-F0-9]{40})") {
    $account2 = $matches[1]
    Write-Host "  OK - Node2 account: $account2" -ForegroundColor Green
} else {
    Write-Host "  ERROR - Failed to create node2 account" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "ACCOUNTS RESET COMPLETE" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "New Accounts:" -ForegroundColor White
Write-Host "  Node1: $account1" -ForegroundColor Cyan
Write-Host "  Node2: $account2" -ForegroundColor Cyan
Write-Host ""
Write-Host "Password: $newPassword" -ForegroundColor Yellow
Write-Host "Password file: password.txt" -ForegroundColor Gray
Write-Host ""

Write-Host "IMPORTANT: Update genesis.json with new account!" -ForegroundColor Yellow
Write-Host "The genesis file needs to pre-fund: $account1" -ForegroundColor Yellow
Write-Host ""

Write-Host "Next steps:" -ForegroundColor White
Write-Host "  1. Update genesis.json alloc section" -ForegroundColor Gray
Write-Host "  2. Run: .\reset_blockchain.ps1" -ForegroundColor Gray
Write-Host "  3. Nodes will start with new accounts" -ForegroundColor Gray
Write-Host ""

# Save account info for later use
@{
    node1Account = $account1
    node2Account = $account2
    password = $newPassword
    passwordFile = "password.txt"
} | ConvertTo-Json | Out-File -FilePath "accounts.json" -Encoding UTF8

Write-Host "Account info saved to: accounts.json" -ForegroundColor Gray
Write-Host ""
