var account = "0xd47af981e288f7c1f1fbd6d2e728f1d1372fb32e";
console.log("Checking progress for " + account);
var bn = eth.blockNumber;
console.log("Block Number: " + bn);
var bal = web3.fromWei(eth.getBalance(account), "ether");
console.log("Balance: " + bal + " ETH");

console.log("Protocols:");
console.log(JSON.stringify(admin.nodeInfo.protocols, null, 2));
