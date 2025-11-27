const { ethers } = require("ethers");
const fs = require("fs");
const path = require("path");

async function main() {
    console.log("Deploying contracts to Ganache...");

    // Connect to Ganache
    const provider = new ethers.JsonRpcProvider("http://127.0.0.1:8545");

    // Use the first account (pre-funded)
    // Ganache default mnemonic: "test test test test test test test test test test test junk"
    // Or we can just use the provider's signer if unlocked, but Ganache accounts are unlocked.
    // However, ethers v6 requires a signer.
    // We'll use a known private key from Ganache or just getSigner().

    const signer = await provider.getSigner(0);
    console.log("Deploying with account:", await signer.getAddress());

    // Load artifacts
    // We need compiled artifacts. Hardhat compiled them to artifacts/
    // If Hardhat compile failed, we might need to compile again.
    // But we have artifacts from previous runs.

    const tokenArtifactPath = path.join(__dirname, "../artifacts/contracts/GpuShareToken.sol/GpuShareToken.json");
    const protocolArtifactPath = path.join(__dirname, "../artifacts/contracts/GpuRentProtocol.sol/GpuRentProtocol.json");

    if (!fs.existsSync(tokenArtifactPath) || !fs.existsSync(protocolArtifactPath)) {
        console.error("Artifacts not found! Please run 'npx hardhat compile' first (even if node fails, compile might work).");
        // Or we can use solc to compile on the fly, but let's assume artifacts exist.
        process.exit(1);
    }

    const tokenArtifact = JSON.parse(fs.readFileSync(tokenArtifactPath, "utf8"));
    const protocolArtifact = JSON.parse(fs.readFileSync(protocolArtifactPath, "utf8"));

    // Deploy Token
    const TokenFactory = new ethers.ContractFactory(tokenArtifact.abi, tokenArtifact.bytecode, signer);
    const token = await TokenFactory.deploy();
    await token.waitForDeployment();
    const tokenAddress = await token.getAddress();
    console.log("Token deployed to:", tokenAddress);

    // Deploy Protocol
    const ProtocolFactory = new ethers.ContractFactory(protocolArtifact.abi, protocolArtifact.bytecode, signer);
    const protocol = await ProtocolFactory.deploy(tokenAddress);
    await protocol.waitForDeployment();
    const protocolAddress = await protocol.getAddress();
    console.log("Protocol deployed to:", protocolAddress);

    // Save deployment info
    const deployment = {
        tokenAddress: tokenAddress,
        protocolAddress: protocolAddress,
        deployer: await signer.getAddress(),
        timestamp: new Date().toISOString(),
        network: "ganache"
    };

    fs.writeFileSync(
        path.join(__dirname, "../deployment.json"),
        JSON.stringify(deployment, null, 2)
    );
    console.log("Deployment saved to deployment.json");

    // Update config.json
    const configPath = path.join(__dirname, "../config.json");
    if (fs.existsSync(configPath)) {
        const config = JSON.parse(fs.readFileSync(configPath, 'utf8'));
        config.contracts.tokenAddress = tokenAddress;
        config.contracts.protocolAddress = protocolAddress;

        // Update private key for worker (use Account #1 from Ganache)
        // We need to know the private key.
        // Ganache deterministic keys (mnemonic: test test ... junk)
        // Account #1 private key: 0x59c6995e998f97a5a0044966f0945389dc9e86dae88c7a8412f4603b6b78690d
        // This is the same as Hardhat's default!
        config.worker.privateKey = "0x59c6995e998f97a5a0044966f0945389dc9e86dae88c7a8412f4603b6b78690d";

        fs.writeFileSync(configPath, JSON.stringify(config, null, 2));
        console.log("Config updated");
    }
}

main().catch((error) => {
    console.error(error);
    process.exitCode = 1;
});
