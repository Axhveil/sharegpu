$DataDir = "./data_dev"

if (Test-Path $DataDir) {
    Write-Warning "Removing existing dev data directory..."
    Remove-Item -Recurse -Force $DataDir
}

Write-Host "Dev mode does not require genesis init."

if ($LASTEXITCODE -eq 0) {
    Write-Host "Initialization successful!" -ForegroundColor Green
} else {
    Write-Error "Initialization failed. Please check if 'geth' is in your PATH."
}
