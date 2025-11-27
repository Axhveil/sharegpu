const { ethers } = require("ethers");
const fs = require("fs");
const path = require("path");

async function main() {
    console.log("Starting manual deployment...");

    // Connect to local node
    const provider = new ethers.JsonRpcProvider("http://127.0.0.1:8545");

    // Get signer (account 0)
    const signer = await provider.getSigner();
    console.log("Deploying with account:", await signer.getAddress());

    // Load Artifacts
    const tokenArtifactPath = path.join(__dirname, "../artifacts/contracts/GpuShareToken.sol/GpuShareToken.json");
    const protocolArtifactPath = path.join(__dirname, "../artifacts/contracts/GpuRentProtocol.sol/GpuRentProtocol.json");

    const tokenArtifact = JSON.parse(fs.readFileSync(tokenArtifactPath, "utf8"));
    const protocolArtifact = JSON.parse(fs.readFileSync(protocolArtifactPath, "utf8"));

    // Deploy Token
    console.log("Deploying Token...");
    const TokenFactory = new ethers.ContractFactory(tokenArtifact.abi, tokenArtifact.bytecode, signer);
    const token = await TokenFactory.deploy();
    await token.waitForDeployment();
    const tokenAddress = await token.getAddress();
    console.log("Token deployed to:", tokenAddress);

    // Deploy Protocol
    console.log("Deploying Protocol...");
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
        network: "localhost"
    };

    fs.writeFileSync(
        path.join(__dirname, "../deployment.json"),
        JSON.stringify(deployment, null, 2)
    );
    console.log("Deployment saved to deployment.json");
}

main().catch((error) => {
    console.error(error);
    process.exitCode = 1;
});
