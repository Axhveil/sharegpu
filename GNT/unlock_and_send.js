var account = "0xd47af981e288f7c1f1fbd6d2e728f1d1372fb32e";
console.log("Unlocking...");
try {
    personal.unlockAccount(account, "password123", 0);
    console.log("Unlocked.");
} catch (e) {
    console.log("Unlock failed: " + e);
}

console.log("Sending tx...");
try {
    var tx = eth.sendTransaction({ from: account, to: account, value: 0 });
    console.log("Tx sent: " + tx);
} catch (e) {
    console.log("Tx failed: " + e);
}

console.log("Starting miner...");
try {
    miner.start(1);
    console.log("Miner started.");
} catch (e) {
    console.log("Miner start failed: " + e);
}
