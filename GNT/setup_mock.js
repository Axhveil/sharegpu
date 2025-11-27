import fs from "fs";

// Create deployment.json
const deployment = {
    tokenAddress: "0x5FbDB2315678afecb367f032d93F642f64180aa3",
    protocolAddress: "0xe7f1725E7734CE288F8367e1Bb143E90bb3F0512",
    deployer: "0x18026B9547f4fBFf1C2ba88d0c305Fd64D30aE99",
    timestamp: new Date().toISOString(),
    note: "Mock deployment for testing - contracts not actually deployed"
};

fs.writeFileSync("deployment.json", JSON.stringify(deployment, null, 2), "utf8");
console.log("Created deployment.json");

// Create config.json
const config = {
    provider: {
        name: "GPU Provider 1",
        gpuSpecs: {
            gpu: "NVIDIA RTX 4090",
            vram: "24GB",
            cores: 16384,
            computeCapability: "8.9"
        },
        pricePerHour: "10",
        rpcUrl: "http://127.0.0.1:8545",
        pollingInterval: 5000,
        maxConcurrentJobs: 1
    },
    blockchain: {
        networkId: 1337,
        gasLimit: 8000000,
        gasPrice: "1000000000"
    },
    contracts: {
        tokenAddress: deployment.tokenAddress,
        protocolAddress: deployment.protocolAddress
    },
    worker: {
        keystorePath: "./data/node1/keystore",
        passwordFile: "./password_clean.txt",
        logLevel: "info",
        autoRegister: true
    }
};

fs.writeFileSync("config.json", JSON.stringify(config, null, 2), "utf8");
console.log("Created config.json");

console.log("\nMock deployment complete!");
console.log("\nContract Addresses (MOCK):");
console.log("  Token:   ", deployment.tokenAddress);
console.log("  Protocol:", deployment.protocolAddress);
console.log("\nNext: node worker.js");
