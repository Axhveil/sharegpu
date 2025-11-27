import { ethers } from "ethers";
import fs from "fs";
import path from "path";
import { fileURLToPath } from "url";

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

async function main() {
    const provider = new ethers.JsonRpcProvider("http://127.0.0.1:8545");

    // Read keystore to get address
    const keystoreDir = path.join(__dirname, "../data/node1/keystore");
    const keystoreFile = fs.readdirSync(keystoreDir)[0];
    const keystorePath = path.join(keystoreDir, keystoreFile);
    const keystoreJson = JSON.parse(fs.readFileSync(keystorePath, "utf8"));
    const address = "0x" + keystoreJson.address;

    console.log("Address:", address);

    const balance = await provider.getBalance(address);
    console.log("Balance:", balance.toString());

    const blockNumber = await provider.getBlockNumber();
    console.log("Block Number:", blockNumber);
}

main().catch((error) => {
    console.error(error);
    process.exitCode = 1;
});
