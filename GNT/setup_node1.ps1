# setup_node1.ps1
$DataDir = ".\data\node1"
if (Test-Path $DataDir) { Remove-Item -Recurse -Force $DataDir }
New-Item -ItemType Directory -Force -Path $DataDir
geth --datadir $DataDir init genesis.json
# Create account
geth --datadir $DataDir account new --password password_clean.txt
