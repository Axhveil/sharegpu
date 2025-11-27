# start_node1.ps1
$DataDir = ".\data\node1"
# We need to unlock the first account. We'll assume it's index 0.
# Network ID 1337
# RPC port 8545
# Mining enabled
geth --datadir $DataDir --networkid 1337 --http --http.addr "0.0.0.0" --http.port 8545 --http.api "eth,net,web3,personal,miner,admin" --http.corsdomain "*" --allow-insecure-unlock --mine --unlock 0 --password password_clean.txt --nodiscover --ipcpath \\.\pipe\geth-node1.ipc
