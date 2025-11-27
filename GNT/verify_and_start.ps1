$Url = "http://localhost:8545"
$Account = "0x7c0d2f26dd18af7121e41a0af25f00e07c2c7c98"

function Invoke-Rpc {
    param($Method, $Params)
    $Body = @{
        jsonrpc = "2.0"
        method = $Method
        params = $Params
        id = 1
    } | ConvertTo-Json -Depth 10
    
    try {
        $Response = Invoke-RestMethod -Uri $Url -Method Post -Body $Body -ContentType "application/json"
        if ($Response.error) {
            Write-Host "RPC Error: $($Response.error | ConvertTo-Json -Depth 5)" -ForegroundColor Red
        }
        return $Response.result
    } catch {
        Write-Error "RPC Call Failed: $_"
        return $null
    }
}

Write-Host "Checking Chain ID..."
$ChainId = Invoke-Rpc "net_version" @()
Write-Host "Chain ID: $ChainId"

Write-Host "Checking Accounts..."
$Accounts = Invoke-Rpc "eth_accounts" @()
Write-Host "Accounts: $($Accounts | ConvertTo-Json)"

Write-Host "Checking Balance of $Account..."
$Balance = Invoke-Rpc "eth_getBalance" @($Account, "latest")
Write-Host "Balance: $Balance"

Write-Host "Checking Block Number..."
$Block = Invoke-Rpc "eth_blockNumber" @()
Write-Host "Block Number: $Block"

Write-Host "Unlocking Account..."
$Unlock = Invoke-Rpc "personal_unlockAccount" @($Account, "password123", 0)
Write-Host "Unlocked: $Unlock"

Write-Host "Starting Miner..."
$Miner = Invoke-Rpc "miner_start" @(1)
Write-Host "Miner Started: $Miner"

Write-Host "Sending Transaction..."
$Tx = Invoke-Rpc "eth_sendTransaction" @(@{from=$Account; to=$Account; value="0x0"})
Write-Host "Tx Hash: $Tx"

Start-Sleep -Seconds 5

Write-Host "Checking Block Number again..."
$Block2 = Invoke-Rpc "eth_blockNumber" @()
Write-Host "Block Number: $Block2"
