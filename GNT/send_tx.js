var account = "0xd47af981e288f7c1f1fbd6d2e728f1d1372fb32e";
console.log("Sending transaction from " + account + " to itself...");
try {
    var tx = eth.sendTransaction({ from: account, to: account, value: 0 });
    console.log("Transaction sent: " + tx);
} catch (e) {
    console.log("Error sending transaction: " + e);
}

console.log("Pending Transactions:");
try {
    console.log(JSON.stringify(eth.pendingTransactions));
} catch (e) {
    console.log("Error getting pending txs: " + e);
}
