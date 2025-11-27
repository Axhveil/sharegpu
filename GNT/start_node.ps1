$DataDir = "./data"
$NetworkId = 1337
$HttpPort = 8545
$WsPort = 8546
$Account = "0x7c0d2f26dd18af7121e41a0af25f00e07c2c7c98"

# Ensure data directory exists (geth init should be run first)
if (-not (Test-Path $DataDir)) {
    Write-Host "Data directory not found. Please run 'geth init --datadir $DataDir genesis.json' first." -ForegroundColor Yellow
}

Write-Host "Starting Geth Node (Dev Mode)..."
geth --dev `
     --datadir data_dev `
     --http `
     --http.addr "127.0.0.1" `
     --http.port $HttpPort `
     --http.corsdomain "*" `
     --http.api "eth,net,web3,personal,miner,admin" `
     --allow-insecure-unlock `
     console

