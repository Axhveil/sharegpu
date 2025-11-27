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

    const artifactPath = path.join(__dirname, "../artifacts/contracts/GpuShareToken.sol/GpuShareToken.json");
    const artifact = JSON.parse(fs.readFileSync(artifactPath, "utf8"));

    const factory = new ethers.ContractFactory(artifact.abi, artifact.bytecode, signer);
    const token = await factory.deploy();

    await token.waitForDeployment();

    console.log("GpuShareToken deployed to:", await token.getAddress());

    const balance = await token.balanceOf(await signer.getAddress());
    console.log("Deployer balance:", balance.toString());
}

main().catch((error) => {
    console.error(error);
    process.exitCode = 1;
});
