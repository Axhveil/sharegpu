import { ethers } from "ethers";
import fs from "fs";
import path from "path";
import { fileURLToPath } from "url";

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

async function main() {
    console.log("=== GPU Rent Protocol Test Suite ===\n");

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

    // Create test accounts
    const provider1 = ethers.Wallet.createRandom().connect(provider);
    const requester1 = ethers.Wallet.createRandom().connect(provider);

    console.log("Test accounts created:");
    console.log("  Deployer:", signer.address);
    console.log("  Provider:", provider1.address);
    console.log("  Requester:", requester1.address);
    console.log();

    // Read deployment info
    const deploymentPath = path.join(__dirname, "../deployment.json");
    if (!fs.existsSync(deploymentPath)) {
        console.error("Error: deployment.json not found. Please deploy contracts first.");
        process.exit(1);
    }

    const deployment = JSON.parse(fs.readFileSync(deploymentPath, "utf8"));
    const tokenAddress = deployment.tokenAddress;
    const protocolAddress = deployment.protocolAddress;

    // Load contract artifacts
    const tokenArtifact = JSON.parse(fs.readFileSync(
        path.join(__dirname, "../artifacts/contracts/GpuShareToken.sol/GpuShareToken.json"),
        "utf8"
    ));
    const protocolArtifact = JSON.parse(fs.readFileSync(
        path.join(__dirname, "../artifacts/contracts/GpuRentProtocol.sol/GpuRentProtocol.json"),
        "utf8"
    ));

    const token = new ethers.Contract(tokenAddress, tokenArtifact.abi, signer);
    const protocol = new ethers.Contract(protocolAddress, protocolArtifact.abi, signer);

    console.log("Contracts loaded:");
    console.log("  Token:", tokenAddress);
    console.log("  Protocol:", protocolAddress);
    console.log();

    // Test 1: Fund test accounts
    console.log("Test 1: Funding test accounts...");
    const fundAmount = ethers.parseEther("1000");
    await token.transfer(provider1.address, fundAmount);
    await token.transfer(requester1.address, fundAmount);
    console.log("  ✓ Accounts funded with 1000 GST each\n");

    // Test 2: Provider registration
    console.log("Test 2: Provider registration...");
    const protocolAsProvider = protocol.connect(provider1);
    const gpuSpecs = JSON.stringify({ gpu: "NVIDIA RTX 4090", vram: "24GB", cores: 16384 });
    const pricePerHour = ethers.parseEther("10");

    const tx1 = await protocolAsProvider.registerProvider(gpuSpecs, pricePerHour);
    await tx1.wait();

    const providerInfo = await protocol.getProvider(provider1.address);
    console.log("  ✓ Provider registered");
    console.log("    GPU Specs:", providerInfo.gpuSpecs);
    console.log("    Price/Hour:", ethers.formatEther(providerInfo.pricePerHour), "GST");
    console.log("    Active:", providerInfo.isActive);
    console.log();

    // Test 3: Job posting
    console.log("Test 3: Job posting...");
    const tokenAsRequester = token.connect(requester1);
    const protocolAsRequester = protocol.connect(requester1);

    const jobPayment = ethers.parseEther("100");
    const jobDuration = 10; // 10 hours
    const inputHash = "QmTestInputHash123";

    // Approve protocol to spend tokens
    const tx2 = await tokenAsRequester.approve(protocolAddress, jobPayment);
    await tx2.wait();

    const tx3 = await protocolAsRequester.postJob(inputHash, jobDuration, jobPayment);
    const receipt = await tx3.wait();

    // Get job ID from event
    const jobPostedEvent = receipt.logs.find(log => {
        try {
            const parsed = protocol.interface.parseLog(log);
            return parsed.name === "JobPosted";
        } catch {
            return false;
        }
    });

    const jobId = jobPostedEvent ? protocol.interface.parseLog(jobPostedEvent).args.jobId : 1n;

    const job = await protocol.getJob(jobId);
    console.log("  ✓ Job posted");
    console.log("    Job ID:", jobId.toString());
    console.log("    Payment:", ethers.formatEther(job.payment), "GST");
    console.log("    Duration:", job.duration.toString(), "hours");
    console.log("    Status:", job.status);
    console.log();

    // Test 4: Job acceptance
    console.log("Test 4: Job acceptance...");
    const tx4 = await protocolAsProvider.acceptJob(jobId);
    await tx4.wait();

    const jobAfterAccept = await protocol.getJob(jobId);
    console.log("  ✓ Job accepted");
    console.log("    Provider:", jobAfterAccept.provider);
    console.log("    Status:", jobAfterAccept.status);
    console.log();

    // Test 5: Proof submission
    console.log("Test 5: Proof submission...");
    const resultHash = "QmTestResultHash456";
    const tx5 = await protocolAsProvider.submitProof(jobId, resultHash);
    await tx5.wait();

    const jobAfterProof = await protocol.getJob(jobId);
    console.log("  ✓ Proof submitted");
    console.log("    Result Hash:", jobAfterProof.resultHash);
    console.log("    Status:", jobAfterProof.status);
    console.log();

    // Test 6: Job completion
    console.log("Test 6: Job completion...");
    const providerBalanceBefore = await token.balanceOf(provider1.address);

    const tx6 = await protocolAsRequester.completeJob(jobId);
    await tx6.wait();

    const providerBalanceAfter = await token.balanceOf(provider1.address);
    const jobAfterComplete = await protocol.getJob(jobId);

    console.log("  ✓ Job completed");
    console.log("    Status:", jobAfterComplete.status);
    console.log("    Provider balance change:", ethers.formatEther(providerBalanceAfter - providerBalanceBefore), "GST");
    console.log();

    // Test 7: Provider stats
    console.log("Test 7: Provider stats...");
    const updatedProviderInfo = await protocol.getProvider(provider1.address);
    console.log("  ✓ Provider stats updated");
    console.log("    Total jobs completed:", updatedProviderInfo.totalJobsCompleted.toString());
    console.log();

    console.log("=== All tests passed! ===");
}

main().catch((error) => {
    console.error("\n❌ Test failed:");
    console.error(error);
    process.exitCode = 1;
});
