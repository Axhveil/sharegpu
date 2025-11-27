console.log("Checking basic connectivity...");
try {
    console.log("Block Number: " + eth.blockNumber);
} catch (e) {
    console.log("Error accessing eth.blockNumber: " + e);
}

try {
    console.log("Mining: " + eth.mining);
} catch (e) {
    console.log("Error accessing eth.mining: " + e);
}

try {
    console.log("Coinbase: " + eth.coinbase);
} catch (e) {
    console.log("Error accessing eth.coinbase: " + e);
}
