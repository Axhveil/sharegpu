console.log("Mining: " + eth.mining);
console.log("Adding peer...");
admin.addPeer("enode://9f91d5f85fa81d30936b26b0cde1e1791071d86b482c2dd313e15145bdd44a65638352b5734a95ffd535d240e3de7d070b118dc105a10dac613f94c74c001a76@127.0.0.1:30304?discport=0");
console.log("Peer count: " + net.peerCount);
