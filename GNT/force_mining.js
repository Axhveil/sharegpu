var account = "0xd47af981e288f7c1f1fbd6d2e728f1d1372fb32e";
console.log("Unlocking account " + account + "...");
try {
    var unlocked = personal.unlockAccount(account, "password123", 0);
    console.log("Account unlocked: " + unlocked);
} catch (e) {
    console.log("Error unlocking: " + e);
}

console.log("Starting miner...");
try {
    miner.start(1);
    console.log("Miner started.");
} catch (e) {
    console.log("Error starting miner: " + e);
}

console.log("Checking mining status...");
try {
    console.log("Mining: " + eth.mining);
} catch (e) {
    console.log("Error checking mining: " + e);
}
