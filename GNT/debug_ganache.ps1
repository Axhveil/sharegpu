# debug_ganache.ps1

Write-Host "Stopping existing node processes..."
Get-Process node -ErrorAction SilentlyContinue | Stop-Process -Force

Write-Host "Starting Ganache with logging..."
# Try running via npx first
$process = Start-Process -FilePath "node" -ArgumentList "node_modules\ganache\dist\node\cli.js", "--wallet.totalAccounts", "10", "--chain.chainId", "1337", "--server.host", "0.0.0.0", "--server.port", "8545", "--miner.blockTime", "0", "--wallet.mnemonic", "`"test test test test test test test test test test test junk`"" -RedirectStandardOutput "ganache.out" -RedirectStandardError "ganache.err" -PassThru -NoNewWindow

Write-Host "Waiting 5 seconds..."
Start-Sleep -Seconds 5

if ($process.HasExited) {
    Write-Host "Ganache process exited immediately!" -ForegroundColor Red
} else {
    Write-Host "Ganache process is running (ID: $($process.Id))" -ForegroundColor Green
}

Write-Host "STDOUT content:"
Get-Content "ganache.out" -ErrorAction SilentlyContinue | Select-Object -Last 20

Write-Host "STDERR content:"
Get-Content "ganache.err" -ErrorAction SilentlyContinue | Select-Object -Last 20
