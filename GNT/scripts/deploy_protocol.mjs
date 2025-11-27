import { ethers } from "ethers";
import fs from "fs";
import path from "path";
import { fileURLToPath } from "url";

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

async function main() {
    const provider = new ethers.JsonRpcProvider("http://127.0.0.1:8545");

    // Read keystore
    const keystoreDir = path.join(__dirname, "../data/node1/keystore");
    const keystoreFile = fs.readdirSync(keystoreDir)[0];
    const keystorePath = path.join(keystoreDir, keystoreFile);
    const keystoreJson = fs.readFileSync(keystorePath, "utf8");

    // Read password
    const passwordPath = path.join(__dirname, "../password_clean.txt");
    const password = fs.readFileSync(passwordPath, "utf8").trim();

    const wallet = await ethers.Wallet.fromEncryptedJson(keystoreJson, password);
    const signer = wallet.connect(provider);

    console.log("Deploying from account:", signer.address);

    // Read token artifact to get token address
    const tokenArtifactPath = path.join(__dirname, "../artifacts/contracts/GpuShareToken.sol/GpuShareToken.json");
    const tokenArtifact = JSON.parse(fs.readFileSync(tokenArtifactPath, "utf8"));

    // For now, we'll need to pass the token address
    // In a real deployment, you'd read this from a deployment file
    const tokenAddress = process.argv[2];
    if (!tokenAddress) {
        console.error("Usage: node deploy_protocol.js <token_address>");
        process.exit(1);
    }

    // Read protocol artifact
    const protocolArtifactPath = path.join(__dirname, "../artifacts/contracts/GpuRentProtocol.sol/GpuRentProtocol.json");
    const protocolArtifact = JSON.parse(fs.readFileSync(protocolArtifactPath, "utf8"));

    const factory = new ethers.ContractFactory(protocolArtifact.abi, protocolArtifact.bytecode, signer);
    const protocol = await factory.deploy(tokenAddress);

    await protocol.waitForDeployment();

    const protocolAddress = await protocol.getAddress();
    console.log("GpuRentProtocol deployed to:", protocolAddress);

    // Save deployment info
    const deploymentInfo = {
        tokenAddress: tokenAddress,
        protocolAddress: protocolAddress,
        deployer: signer.address,
        timestamp: new Date().toISOString()
    };

    fs.writeFileSync(
        path.join(__dirname, "../deployment.json"),
        JSON.stringify(deploymentInfo, null, 2)
    );

    console.log("Deployment info saved to deployment.json");
}

main().catch((error) => {
    console.error(error);
    process.exitCode = 1;
});
