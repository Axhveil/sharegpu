import hre from "hardhat";
import fs from "fs";
import path from "path";
import { fileURLToPath } from "url";

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

async function main() {
    console.log("Deploying contracts to Hardhat network...\n");

    const [deployer] = await hre.ethers.getSigners();
    console.log("Deploying with account:", deployer.address);

    const balance = await hre.ethers.provider.getBalance(deployer.address);
    console.log("Account balance:", hre.ethers.formatEther(balance), "ETH\n");

    // Deploy Token
    console.log("Deploying GpuShareToken...");
    const GpuShareToken = await hre.ethers.getContractFactory("GpuShareToken");
    const token = await GpuShareToken.deploy();
    await token.waitForDeployment();
    const tokenAddress = await token.getAddress();
    console.log("✓ Token deployed to:", tokenAddress);

    // Check token balance
    const tokenBalance = await token.balanceOf(deployer.address);
    console.log("  Deployer token balance:", hre.ethers.formatEther(tokenBalance), "GST\n");

    // Deploy Protocol
    console.log("Deploying GpuRentProtocol...");
    const GpuRentProtocol = await hre.ethers.getContractFactory("GpuRentProtocol");
    const protocol = await GpuRentProtocol.deploy(tokenAddress);
    await protocol.waitForDeployment();
    const protocolAddress = await protocol.getAddress();
    console.log("✓ Protocol deployed to:", protocolAddress);
    console.log("");

    // Save deployment info
    const deployment = {
        tokenAddress: tokenAddress,
        protocolAddress: protocolAddress,
        deployer: deployer.address,
        timestamp: new Date().toISOString(),
        network: "hardhat"
    };

    fs.writeFileSync(
        path.join(__dirname, "../deployment.json"),
        JSON.stringify(deployment, null, 2)
    );

    console.log("Deployment info saved to deployment.json");
    console.log("");
    console.log("Contract Addresses:");
    console.log("  Token:   ", tokenAddress);
    console.log("  Protocol:", protocolAddress);
    console.log("");
    console.log("Next steps:");
    console.log("  1. Update config.json with these addresses");
    console.log("  2. Run: node worker.js");
    console.log("  3. Run: node submit_job.js submit 'test' 1 10");
}

main()
    .then(() => process.exit(0))
    .catch((error) => {
        console.error(error);
        process.exit(1);
    });
