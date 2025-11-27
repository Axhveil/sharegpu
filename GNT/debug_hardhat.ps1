# debug_hardhat.ps1

Write-Host "Stopping existing node processes..."
Get-Process node -ErrorAction SilentlyContinue | Stop-Process -Force

Write-Host "Starting Hardhat Node with logging..."
$process = Start-Process -FilePath "node" -ArgumentList "node_modules/hardhat/internal/cli/cli.js", "node", "--config", "hardhat.config.cjs" -RedirectStandardOutput "hardhat.out" -RedirectStandardError "hardhat.err" -PassThru -NoNewWindow

Write-Host "Waiting 5 seconds..."
Start-Sleep -Seconds 5

if ($process.HasExited) {
    Write-Host "Hardhat process exited immediately!" -ForegroundColor Red
} else {
    Write-Host "Hardhat process is running (ID: $($process.Id))" -ForegroundColor Green
}

Write-Host "STDOUT content:"
Get-Content "hardhat.out" -ErrorAction SilentlyContinue | Select-Object -Last 20

Write-Host "STDERR content:"
Get-Content "hardhat.err" -ErrorAction SilentlyContinue | Select-Object -Last 20
