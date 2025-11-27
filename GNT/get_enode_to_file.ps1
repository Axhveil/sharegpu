param([int]$Port)
$body = @{
    jsonrpc = "2.0"
    method = "admin_nodeInfo"
    params = @()
    id = 1
} | ConvertTo-Json
try {
    $response = Invoke-RestMethod -Uri "http://127.0.0.1:$Port" -Method Post -Body $body -ContentType "application/json"
    $response.result.enode | Out-File -FilePath "enode_$Port.txt" -Encoding ascii
} catch {
    Write-Error $_.Exception.Message
}
