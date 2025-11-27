param([int]$Port)
$body = @{
    jsonrpc = "2.0"
    method = "miner_start"
    params = @(1)
    id = 1
} | ConvertTo-Json
try {
    $response = Invoke-RestMethod -Uri "http://127.0.0.1:$Port" -Method Post -Body $body -ContentType "application/json"
    Write-Output "Mining started: $($response.result)"
} catch {
    Write-Error $_.Exception.Message
}
