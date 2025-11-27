param([int]$Port, [string]$Enode)
$body = @{
    jsonrpc = "2.0"
    method = "admin_addPeer"
    params = @($Enode)
    id = 1
} | ConvertTo-Json
try {
    $response = Invoke-RestMethod -Uri "http://127.0.0.1:$Port" -Method Post -Body $body -ContentType "application/json"
    Write-Output "Peer added: $($response.result)"
} catch {
    Write-Error $_.Exception.Message
}
