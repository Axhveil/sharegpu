# start_node2.ps1
$DataDir = ".\data\node2"
# Network ID 1337
# RPC port 8546
# No mining
# Port 30304 for p2p (default is 30303, used by node1)
geth --datadir $DataDir --networkid 1337 --http --http.addr "0.0.0.0" --http.port 8546 --http.api "eth,net,web3,personal,admin" --http.corsdomain "*" --port 30304 --nodiscover --ipcpath \\.\pipe\geth-node2.ipc --authrpc.port 8552
