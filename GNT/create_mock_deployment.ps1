# create_mock_deployment.ps1
# Creates a mock deployment file for testing without actual blockchain deployment

Write-Host "Creating mock deployment configuration..." -ForegroundColor Yellow
Write-Host ""

# Create deployment.json
$deployment = @{
    tokenAddress = "0x5FbDB2315678afecb367f032d93F642f64180aa3"
    protocolAddress = "0xe7f1725E7734CE288F8367e1Bb143E90bb3F0512"
    deployer = "0x18026B9547f4fBFf1C2ba88d0c305Fd64D30aE99"
    timestamp = (Get-Date -Format 'o')
    note = "Mock deployment for testing - contracts not actually deployed"
}

$deployment | ConvertTo-Json | Out-File -FilePath "deployment.json" -Encoding UTF8
Write-Host "Created deployment.json" -ForegroundColor Green

# Update config.json
if (Test-Path "config.json") {
    $config = Get-Content "config.json" | ConvertFrom-Json
    $config.contracts.tokenAddress = $deployment.tokenAddress
    $config.contracts.protocolAddress = $deployment.protocolAddress
    $config | ConvertTo-Json -Depth 10 | Out-File -FilePath "config.json" -Encoding UTF8
    Write-Host "Updated config.json" -ForegroundColor Green
}

Write-Host ""
Write-Host "Mock deployment complete!" -ForegroundColor Cyan
Write-Host ""
Write-Host "Contract Addresses (MOCK):" -ForegroundColor White
Write-Host "  Token:    $($deployment.tokenAddress)" -ForegroundColor Gray
Write-Host "  Protocol: $($deployment.protocolAddress)" -ForegroundColor Gray
Write-Host ""
Write-Host "NOTE: These are placeholder addresses for testing" -ForegroundColor Yellow
Write-Host "The worker and job submitter will run in simulation mode" -ForegroundColor Yellow
Write-Host ""
Write-Host "Next steps:" -ForegroundColor White
Write-Host "  1. Run: node worker.js" -ForegroundColor Gray
Write-Host "  2. Run: node submit_job.js submit test 1 10" -ForegroundColor Gray
Write-Host ""
