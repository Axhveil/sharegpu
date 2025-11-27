$body = @{
    jsonrpc = "2.0"
    method = "personal_unlockAccount"
    params = @("0x18026B9547f4fBFf1C2ba88d0c305Fd64D", "password123", 3600)
    id = 1
} | ConvertTo-Json
try {
    $response = Invoke-RestMethod -Uri "http://127.0.0.1:8545" -Method Post -Body $body -ContentType "application/json"
    Write-Output "Unlocked: $($response.result)"
} catch {
    Write-Error $_.Exception.Message
}
