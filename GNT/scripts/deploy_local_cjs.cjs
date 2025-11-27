const hre = require("hardhat");
const fs = require("fs");
const path = require("path");

async function main() {
    console.log("Deploying contracts to Localhost...");

    const [deployer] = await hre.ethers.getSigners();
    console.log("Deploying with account:", deployer.address);

    // Deploy Token
    const GpuShareToken = await hre.ethers.getContractFactory("GpuShareToken");
    const token = await GpuShareToken.deploy();
    await token.waitForDeployment();
    const tokenAddress = await token.getAddress();
    console.log("Token deployed to:", tokenAddress);

    // Deploy Protocol
    const GpuRentProtocol = await hre.ethers.getContractFactory("GpuRentProtocol");
    const protocol = await GpuRentProtocol.deploy(tokenAddress);
    await protocol.waitForDeployment();
    const protocolAddress = await protocol.getAddress();
    console.log("Protocol deployed to:", protocolAddress);

    // Save deployment info
    const deployment = {
        tokenAddress: tokenAddress,
        protocolAddress: protocolAddress,
        deployer: deployer.address,
        timestamp: new Date().toISOString(),
        network: "localhost"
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
        fs.writeFileSync(configPath, JSON.stringify(config, null, 2));
        console.log("Config updated");
    }
}

main().catch((error) => {
    console.error(error);
    process.exitCode = 1;
});
