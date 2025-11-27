import { ethers } from "ethers";

async function main() {
    const provider = new ethers.JsonRpcProvider("http://127.0.0.1:8545");

    console.log("Starting miner...");

    try {
        // Start mining with 1 thread
        await provider.send("miner_start", [1]);
        console.log("✓ Mining started");

        // Wait a moment
        await new Promise(resolve => setTimeout(resolve, 2000));

        // Check mining status
        const mining = await provider.send("eth_mining", []);
        console.log("Mining active:", mining);

        // Check hashrate
        const hashrate = await provider.send("eth_hashrate", []);
        console.log("Hashrate:", hashrate);

    } catch (error) {
        console.error("Error:", error.message);
    }
}

main();
