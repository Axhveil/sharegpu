param([int]$Port)
$body = @{
    jsonrpc = "2.0"
    method = "net_peerCount"
    params = @()
    id = 1
} | ConvertTo-Json
$body2 = @{
    jsonrpc = "2.0"
    method = "eth_blockNumber"
    params = @()
    id = 2
} | ConvertTo-Json

try {
    $response = Invoke-RestMethod -Uri "http://127.0.0.1:$Port" -Method Post -Body $body -ContentType "application/json"
    Write-Output "Peers: $($response.result)"
    
    $response2 = Invoke-RestMethod -Uri "http://127.0.0.1:$Port" -Method Post -Body $body2 -ContentType "application/json"
    Write-Output "Block: $($response2.result)"

    $body3 = @{
        jsonrpc = "2.0"
        method = "eth_mining"
        params = @()
        id = 3
    } | ConvertTo-Json
    $response3 = Invoke-RestMethod -Uri "http://127.0.0.1:$Port" -Method Post -Body $body3 -ContentType "application/json"
    Write-Output "Mining: $($response3.result)"

    $body4 = @{
        jsonrpc = "2.0"
        method = "eth_hashrate"
        params = @()
        id = 4
    } | ConvertTo-Json
    $response4 = Invoke-RestMethod -Uri "http://127.0.0.1:$Port" -Method Post -Body $body4 -ContentType "application/json"
    Write-Output "Hashrate: $($response4.result)"
} catch {
    Write-Error $_.Exception.Message
}
